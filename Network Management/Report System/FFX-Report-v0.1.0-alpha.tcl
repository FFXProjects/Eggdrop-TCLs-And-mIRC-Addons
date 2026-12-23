# FFX Report System v0.1.0-alpha
# FFX Projects | IRCHistory.eu | FireFoX
# Historical origin: IrCQNet ChanOps Report System.
# Original author unknown (possibly rmm); historical revision: George, 2012.
# Independent modern implementation, 2026.
# Eggdrop 1.10.x / Tcl 8.6
# Enable each reportable channel: .chanset #channel +chanreport
# !report #channel reason  (help channel)
# !repack #channel        (staff channel, local Eggdrop +o)

namespace eval ::ffxreport {
    # SETTINGS
    variable help_channel "#YourHelpChannel"
    variable staff_channel "#YourStaffChannel"
    variable max_reports 3
    variable report_window 600
    variable pending_ttl 3600
    variable selfreport_timeout 120

    variable logo "\002\00307\[FFX Report\]\017"
    variable recent
    variable pending
    variable selfreport_block
    if {![info exists selfreport_block]} { set selfreport_block {} }
    variable scope
    set current_scope [list $help_channel $staff_channel]
    if {![info exists scope] || $scope ne $current_scope} {
        set recent {}
        set pending {}
        set selfreport_block {}
    }
    set scope $current_scope
}

setudef flag chanreport

proc ::ffxreport::channel_name {name} {
    # Only ordinary #channels; no lists, wildcards or IRC command parameters.
    return [regexp {^#[^ ,:\x00-\x20\x7f*?]{1,79}$} $name]
}

proc ::ffxreport::configured {name} {
    if {![channel_name $name]} { return "" }
    foreach chan [channels] {
        if {[rfcequal $name $chan]} { return $chan }
    }
    return ""
}

proc ::ffxreport::key_for {table name} {
    foreach key [dict keys $table] {
        if {[rfcequal $key $name]} { return $key }
    }
    return $name
}

proc ::ffxreport::ready {} {
    variable help_channel
    variable staff_channel
    variable max_reports
    variable report_window
    variable pending_ttl
    variable selfreport_timeout
    if {[rfcequal $help_channel $staff_channel]} { return 0 }
    foreach value [list $max_reports $report_window $pending_ttl $selfreport_timeout] {
        if {![string is integer -strict $value] || $value < 1} { return 0 }
    }
    foreach chan [list $help_channel $staff_channel] {
        if {![channel_name $chan] || ![validchan $chan] || ![botonchan $chan]} {
            return 0
        }
    }
    return 1
}

proc ::ffxreport::clean {text} {
    regsub -all {\x03[0-9]{0,2}(,[0-9]{1,2})?} $text "" text
    regsub -all {[\x00-\x1f\x7f]} $text " " text
    return [string range [string trim $text] 0 300]
}

proc ::ffxreport::send {command target message} {
    variable logo
    set line "$command $target :$logo $message"
    # Bound encoded IRC line, leaving space for the reset and CRLF.
    while {[string length [encoding convertto utf-8 $line]] > 509} {
        set line [string range $line 0 end-1]
    }
    puthelp "${line}\017"
}

proc ::ffxreport::notice {nick text} {
    send NOTICE $nick $text
}

proc ::ffxreport::present {nick host chan} {
    expr {$host ne "" && [validchan $chan] && [botonchan $chan] &&
          [onchan $nick $chan] && [getchanhost $nick $chan] eq $host}
}

proc ::ffxreport::prune {args} {
    variable recent
    variable pending
    variable selfreport_block
    variable report_window
    variable pending_ttl
    set now [clock seconds]
    dict for {host until} $selfreport_block {
        if {$now >= $until} { dict unset selfreport_block $host }
    }
    foreach key [dict keys $recent] {
        set keep {}
        foreach stamp [dict get $recent $key] {
            if {$now - $stamp < $report_window} { lappend keep $stamp }
        }
        if {[llength $keep]} {
            dict set recent $key $keep
        } else {
            dict unset recent $key
        }
    }
    foreach key [dict keys $pending] {
        set keep {}
        foreach record [dict get $pending $key] {
            if {$now - [dict get $record time] < $pending_ttl} {
                lappend keep $record
            }
        }
        if {[llength $keep]} {
            dict set pending $key $keep
        } else {
            dict unset pending $key
        }
    }
    return 0
}

proc ::ffxreport::report {nick host hand chan text} {
    variable help_channel
    variable staff_channel
    variable max_reports
    variable report_window
    variable recent
    variable pending
    variable selfreport_timeout
    variable selfreport_block

    if {![rfcequal $chan $help_channel] || [isbotnick $nick] ||
        ![present $nick $host $chan]} { return 0 }
    if {![ready]} {
        notice $nick "The report system is currently unavailable. Please try again later."
        return 0
    }

    # Parse plain text, never as a Tcl list or executable code.
    prune
    set now [clock seconds]
    set wanted ""
    set reason ""
    regexp {^\s*(\S+)(?:\s+(.*))?$} [string trim $text] -> wanted reason
    # The temporary mute applies only to invalid/non-channel targets,
    # keyed to the observed user@host so NICK does not bypass it.
    if {![channel_name $wanted] && [dict exists $selfreport_block $host]} {
        return 0
    }
    if {[rfcequal $wanted $nick]} {
        dict set selfreport_block $host [expr {$now + $selfreport_timeout}]
        notice $nick "hmmm $nick, it seems like you want to report yourself. I get it you are honest but please!"
        return 0
    }
    if {$wanted eq "" || [set reason [clean $reason]] eq ""} {
        notice $nick "Usage: !report #channel reason"
        return 0
    }
    if {![channel_name $wanted]} {
        notice $nick "You can only report channels. Usage: !report #channel reason"
        return 0
    }
    set target [configured $wanted]
    if {$target eq "" || ![channel get $target chanreport]} {
        notice $nick "Reports for that channel are not accepted."
        return 0
    }

    set key [key_for $recent $target]
    set count 0
    if {[dict exists $recent $key]} {
        set count [llength [dict get $recent $key]]
    }
    if {$count >= $max_reports} {
        set wait [expr {max(1,$report_window - ($now - [lindex [dict get $recent $key] 0]))}]
        notice $nick "The report limit for $target has been reached. Please try again in $wait seconds."
        return 0
    }

    # Forward one staff line per accepted report. Do not expose user@host.
    send PRIVMSG $staff_channel "Report for $target from $nick: $reason"
    dict lappend recent $key $now
    set key [key_for $pending $target]
    dict lappend pending $key [dict create nick $nick host $host time $now]
    notice $nick "Your report for $target has been submitted to the staff. Please do not duplicate it."
    return 0
}

proc ::ffxreport::repack {nick host hand chan text} {
    variable help_channel
    variable staff_channel
    variable pending

    if {![rfcequal $chan $staff_channel] || [isbotnick $nick] ||
        ![present $nick $host $chan]} { return 0 }
    # The wildcard skips the global section; require the local o flag.
    if {$hand eq "*" || ![validuser $hand] ||
        ![matchattr $hand "*|+o" $chan]} {
        notice $nick "Access denied. Local Eggdrop +o access is required on the staff channel."
        return 0
    }
    if {![ready]} {
        notice $nick "The report system is currently unavailable. Please try again later."
        return 0
    }
    set target [string trim $text]
    if {![channel_name $target]} {
        notice $nick "Usage: !repack #channel"
        return 0
    }
    prune
    set key [key_for $pending $target]
    if {![dict exists $pending $key]} {
        notice $nick "No pending reports for $target."
        return 0
    }

    set records [dict get $pending $key]
    # One acknowledgement in the help channel, regardless of report count.
    send PRIVMSG $help_channel "Reports regarding $key have been acknowledged by the staff."
    set notified {}
    foreach record $records {
        set recipient [dict get $record nick]
        set identity [dict get $record host]
        if {![present $recipient $identity $help_channel]} { continue }
        set duplicate 0
        foreach prior $notified {
            if {[rfcequal $recipient $prior]} { set duplicate 1; break }
        }
        if {$duplicate} { continue }
        notice $recipient "Your report for $key has been acknowledged by the staff."
        lappend notified $recipient
    }
    dict unset pending $key
    # Deliberately leave recent timestamps untouched.
    notice $nick "Acknowledged [llength $records] report(s) for $key."
    return 0
}

proc ::ffxreport::nick_change {nick host hand chan newnick} {
    variable help_channel
    variable pending
    if {![rfcequal $chan $help_channel]} { return 0 }
    foreach key [dict keys $pending] {
        set records {}
        foreach record [dict get $pending $key] {
            if {[rfcequal $nick [dict get $record nick]] &&
                $host eq [dict get $record host]} {
                dict set record nick $newnick
            }
            lappend records $record
        }
        dict set pending $key $records
    }
    return 0
}

proc ::ffxreport::disconnect {event args} {
    variable pending
    variable selfreport_block
    # Do not carry reporter identities across an IRC connection boundary.
    # Retain short-lived rate history on reconnect.
    set pending {}
    set selfreport_block {}
}

foreach {type mask handler} {
    pub !report report
    pub !repack repack
    nick * nick_change
    time {* * * * *} prune
    evnt disconnect-server disconnect
} {
    catch {unbind $type - $mask ::ffxreport::$handler}
    bind $type - $mask ::ffxreport::$handler
}

putlog "FFX Report System v0.1.0-alpha loaded."
