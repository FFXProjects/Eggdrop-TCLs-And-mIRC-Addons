# FFX Services Info v0.1.0-alpha — Detection and INFO Request Engine
# FFX Projects | IRCHistory.eu | FireFoX
# Enable: .chanset #channel +ffxinfo
# Usage: !info Nickname or !info #channel (account name in CService mode).
# .ffxinfostatus / .ffxinfodetect — global owners only.
# Eggdrop 1.10.x / Tcl 8.6

namespace eval ::ffxinfo {
    # SETTINGS
    variable command_channel "#YourCommandChannel" ;# Set your own command channel.
    # Timing values in seconds
    variable startup_delay 10
    variable timeout 12
    variable gap 2

    variable state
    variable mode
    variable notified
    variable pending_alert
    variable pending
    variable kind
    variable target
    variable services
    variable versions
    variable software
    variable software_server
    variable initialized

    if {![info exists initialized]} {
        set initialized 0
        set state OFFLINE
        set mode UNKNOWN
        set notified 0
        set pending_alert ""
        set pending {}
        set kind ""
        set target ""
        set services {}
        set versions {}
        set software Unavailable
        set software_server ""
    }
}

proc ::ffxinfo::online {} {
    expr {[info exists ::server-online] && [set ::server-online] > 0}
}

proc ::ffxinfo::clean {text} {
    regsub -all {[\x00-\x1f\x7f]} $text " " text
    return [string range [string trim $text] 0 300]
}

proc ::ffxinfo::server_name {name} {
    # Server names only; no wildcard or additional parameters.
    expr {[string length $name] <= 253 &&
          [regexp {^[A-Za-z0-9][A-Za-z0-9.-]*\.[A-Za-z0-9.-]+$} $name]}
}

proc ::ffxinfo::cancel {} {
    catch {killutimer ffx.info.detect}
}

proc ::ffxinfo::schedule {seconds action} {
    cancel
    utimer $seconds [list ::ffxinfo::$action] 1 ffx.info.detect
}

proc ::ffxinfo::clear {} {
    if {[llength [info commands ::ffxinfo::request_cancel]]} { request_cancel }
    variable pending
    variable kind
    variable target
    variable services
    variable versions
    variable software
    variable software_server
    variable mode
    cancel
    set pending {}
    set kind ""
    set target ""
    set services {}
    foreach nick {X NickServ ChanServ} {
        dict set services $nick [dict create status PENDING host "" server "" realname ""]
    }
    set versions {}
    set software Unavailable
    set software_server ""
    set mode UNKNOWN
}

proc ::ffxinfo::start {delay} {
    variable state
    variable pending
    clear
    if {![online]} {
        set state OFFLINE
        return
    }
    set state DETECTING
    set pending {{version services*} {whois X} {whois NickServ} {whois ChanServ}}
    schedule $delay next
}

proc ::ffxinfo::event {event args} {
    variable startup_delay
    variable state
    variable notified
    variable pending_alert
    if {$event eq "init-server"} {
        set notified 0
        set pending_alert ""
        start $startup_delay
    } elseif {$event eq "disconnect-server"} {
        clear
        set state OFFLINE
        set notified 0
        set pending_alert ""
    }
}

proc ::ffxinfo::next {} {
    variable state
    variable pending
    variable kind
    variable target
    variable timeout
    if {![online]} { event disconnect-server; return }
    if {$state ne "DETECTING"} { return }
    if {![llength $pending]} {
        classify
        return
    }

    lassign [lindex $pending 0] kind target
    set pending [lrange $pending 1 end]
    schedule $timeout expired
    if {[catch {putserv "[string toupper $kind] $target"}]} {
        expired
    }
}

proc ::ffxinfo::advance {} {
    variable kind
    variable target
    variable gap
    set kind ""
    set target ""
    schedule $gap next
}

proc ::ffxinfo::expired {} {
    variable kind
    variable target
    variable services
    if {$kind eq "whois" && $target ne ""} {
        # Timeout is never proof of absence.
        dict set services $target status UNKNOWN
    }
    advance
}

proc ::ffxinfo::identify {text} {
    switch -glob -- [string tolower $text] {
        *gnuworld* { return GNUWorld }
        *anope* { return Anope }
        *xtheme* { return Xtheme }
        *atheme* { return Atheme }
        *services.dal.net-* { return "DALnet Services" }
    }
    return Unknown
}

proc ::ffxinfo::raw {from code text} {
    variable state
    variable kind
    variable target
    variable services
    variable versions
    if {$state ne "DETECTING" || $kind eq "" ||
        ![regexp {^([^ ]+) +([^ ]+)(?: +(.*))?$} $text -> recipient item rest] ||
        ![isbotnick $recipient]} { return 0 }

    if {$kind eq "whois"} {
        if {![rfcequal $target $item]} { return 0 }
        switch -- $code {
            311 {
                if {[regexp {^([^ ]+) +([^ ]+) +\* +:(.*)$} $rest -> ident host realname]} {
                    dict set services $target host [clean "$ident@$host"]
                    dict set services $target realname [clean $realname]
                }
            }
            312 {
                set server [lindex [regexp -all -inline {\S+} $rest] 0]
                if {[server_name $server]} { dict set services $target server $server }
            }
            401 {
                if {[dict get $services $target host] eq ""} {
                    dict set services $target status NOT_FOUND
                } else {
                    dict set services $target status UNKNOWN
                }
                advance
            }
            318 {
                dict set services $target status [expr {
                    [dict get $services $target host] ne "" ? "FOUND" : "UNKNOWN"
                }]
                advance
            }
        }
    } elseif {$kind eq "version"} {
        if {$code eq "402" && [string equal -nocase $target $item]} {
            advance
        } elseif {$code eq "351"} {
            # 351: recipient version server :comments
            # Some services vary the descriptive version text; inspect all of it.
            set reported [lindex [regexp -all -inline {\S+} $rest] 0]
            set actual ""
            foreach candidate [list $from $reported] {
                if {[server_name $candidate] &&
                    [string match -nocase $target $candidate]} {
                    set actual $candidate
                    break
                }
            }
            if {$actual ne ""} {
                dict set versions [string tolower $actual] [identify "$item $rest"]
                advance
            }
        }
    }
    return 0
}

proc ::ffxinfo::announce {} {
    variable state
    variable command_channel
    variable pending_alert
    if {$state ne "HALTED" || $pending_alert eq "" ||
        ![validchan $command_channel] || ![botonchan $command_channel]} { return }
    puthelp "PRIVMSG $command_channel :\[FFX Info\] $pending_alert"
    set pending_alert ""
}

proc ::ffxinfo::join {nick host hand chan} {
    variable command_channel
    variable pending_alert
    variable state
    if {$state eq "HALTED" && $pending_alert ne "" &&
        [isbotnick $nick] && [rfcequal $chan $command_channel]} {
        # The bot has just joined its configured command channel.
        puthelp "PRIVMSG $chan :\[FFX Info\] $pending_alert"
        set pending_alert ""
    }
    return 0
}

proc ::ffxinfo::notify_owners {message} {
    variable notified
    variable pending_alert
    if {$notified} { announce; return }
    set notified 1
    set pending_alert $message
    announce
    putlog "FFX Info: $message"
    foreach hand [userlist +n] {
        if {[catch {sendnote FFX-Info $hand "\[FFX Info\] $message"} result] ||
            $result ni {1 2 4 5}} {
            putlog "FFX Info: unable to deliver owner note to $hand."
        }
    }
}

proc ::ffxinfo::classify {} {
    variable state
    variable mode
    variable services
    variable versions
    variable software
    variable software_server
    variable pending_alert
    variable pending
    variable gap

    set ns [dict get $services NickServ status]
    set cs [dict get $services ChanServ status]
    set x [dict get $services X status]

    if {$ns eq "FOUND" && $cs eq "FOUND"} {
        set mode SERVICES
        set selected {NickServ ChanServ}
    } elseif {$ns eq "NOT_FOUND" && $cs eq "NOT_FOUND" && $x eq "FOUND"} {
        set mode CSERVICE
        set selected {X}
    } else {
        set mode [expr {$ns eq "NOT_FOUND" && $cs eq "NOT_FOUND" &&
                         $x eq "NOT_FOUND" ? "UNSUPPORTED" : "UNKNOWN"}]
        cancel
        set state HALTED
        if {$mode eq "UNSUPPORTED"} {
            notify_owners "HALT ALL: No supported IRC services were detected on this network."
        } else {
            notify_owners "HALT ALL: Service detection incomplete or inconclusive."
        }
        return
    }

    # Identify software only from a server associated with the selected mode.
    # An unrecognized or missing VERSION never disables an otherwise found mode.
    set fallback {}
    foreach nick $selected {
        set server [dict get $services $nick server]
        if {![server_name $server]} { continue }
        set key [string tolower $server]
        if {[dict exists $versions $key]} {
            set candidate [dict get $versions $key]
            if {($mode eq "CSERVICE" && $candidate eq "GNUWorld") ||
                ($mode eq "SERVICES" && $candidate in {Anope Atheme Xtheme "DALnet Services"})} {
                set software $candidate
                set software_server $server
                break
            }
        }
        # Probe each otherwise untested exact server once.
        if {![dict exists $versions $key]} {
            dict set versions $key Unavailable
            lappend fallback [list version $server]
        }
    }

    if {$software eq "Unavailable" && [llength $fallback]} {
        set pending $fallback
        schedule $gap next
        return
    }

    cancel
    set state COMPLETE
    set pending_alert ""
    putlog "FFX Info: Mode $mode | Software $software | Detection COMPLETE (identity not authenticated)."
}

proc ::ffxinfo::status {hand idx text} {
    variable state
    variable mode
    variable target
    variable kind
    variable services
    variable software
    variable software_server
    variable pending_alert
    variable command_channel
    putdcc $idx "FFX Services Info v0.1.0-alpha | Detection: $state | Mode: $mode"
    foreach nick {X NickServ ChanServ} {
        if {![dict exists $services $nick]} {
            putdcc $idx "$nick: UNCHECKED"
            continue
        }
        set record [dict get $services $nick]
        set line "$nick: [dict get $record status]"
        foreach {field label} {host Host server Server realname Realname} {
            if {[dict get $record $field] ne ""} {
                append line " | $label: [dict get $record $field]"
            }
        }
        putdcc $idx $line
    }
    set hint NO
    if {[dict exists $services X realname] &&
        [string equal -nocase [dict get $services X realname] {For help type: /msg X help}]} {
        set hint YES
    }
    putdcc $idx "CService realname hint: $hint | Software: $software | Version server: $software_server"
    putdcc $idx "Command channel: $command_channel | Alert pending: [expr {$pending_alert ne "" ? "YES" : "NO"}]"
    if {$kind ne ""} { putdcc $idx "Active probe: [string toupper $kind] $target" }
    set authorized {}
    if {$state eq "COMPLETE"} {
        foreach service {X NickServ ChanServ} {
            if {[trusted $service]} { lappend authorized $service }
        }
    }
    putdcc $idx "Trusted service hosts: [::join $authorized {, }] | Active INFO: [expr {[dict size $::ffxinfo::request] ? "YES" : "NO"}]"
    putdcc $idx "Trust is based on configured service user@host, not cryptographic authentication."
    return 0
}

proc ::ffxinfo::detect {hand idx text} {
    variable state
    if {![online]} {
        putdcc $idx "FFX Info: not connected."
    } elseif {$state eq "DETECTING"} {
        putdcc $idx "FFX Info: detection already running."
    } else {
        start 1
        putdcc $idx "FFX Info: detection scheduled."
    }
    return 0
}

foreach event {init-server disconnect-server} {
    catch {unbind evnt - $event ::ffxinfo::event}
    bind evnt - $event ::ffxinfo::event
}
catch {unbind join - * ::ffxinfo::join}
bind join - * ::ffxinfo::join
foreach code {311 312 318 401 351 402} {
    catch {unbind raw - $code ::ffxinfo::raw}
    bind raw - $code ::ffxinfo::raw
}
foreach {cmd handler} {ffxinfostatus status ffxinfodetect detect} {
    catch {unbind dcc n $cmd ::ffxinfo::$handler}
    bind dcc n $cmd ::ffxinfo::$handler
}

# INFO request engine — data-only parser, no raw service notice forwarding.
namespace eval ::ffxinfo {
    # Confirm the service user@host identities with your network administrator.
    # Exact entries only; add other verified service hosts as needed.
    variable trusted_hosts [dict create \
        X {cservice@irchistory.eu} \
        NickServ {service@dal.net} \
        ChanServ {service@dal.net}]
    variable include_addresses 0
    variable info_timeout 20
    variable info_quiet 3
    variable info_cooldown 5
    variable info_limit 16
    variable info_logo "\002\00307\[FFX Info\]\017"
    variable request
    variable next_info
    if {![info exists request]} { set request {} }
    if {![info exists next_info]} { set next_info 0 }
}

proc ::ffxinfo::trusted {service} {
    variable services
    variable trusted_hosts
    expr {[dict exists $services $service] &&
          [dict get $services $service status] eq "FOUND" &&
          [dict exists $trusted_hosts $service] &&
          [dict get $services $service host] ne "" &&
          [dict get $services $service host] in [dict get $trusted_hosts $service]}
}

proc ::ffxinfo::info_enabled {chan} {
    expr {[validchan $chan] && [botonchan $chan] && [channel get $chan ffxinfo]}
}

proc ::ffxinfo::request_cancel {} {
    variable request
    variable info_cooldown
    variable next_info
    catch {killutimer ffx.info.request}
    set request {}
    set next_info [expr {[clock seconds] + $info_cooldown}]
}

proc ::ffxinfo::request_timer {seconds action} {
    catch {killutimer ffx.info.request}
    utimer $seconds [list ::ffxinfo::$action] 1 ffx.info.request
}

proc ::ffxinfo::notice_text {text} {
    # Strip IRC formatting before comparison; never evaluate service text.
    regsub -all {\x03[0-9]{0,2}(,[0-9]{1,2})?} $text "" text
    regsub -all {[\x00-\x1f\x7f]} $text "" text
    return [string range [string trim $text] 0 350]
}

proc ::ffxinfo::reply {nick text} {
    variable info_logo
    set line "NOTICE $nick :$info_logo $text"
    while {[string length [encoding convertto utf-8 $line]] > 509} {
        set line [string range $line 0 end-1]
    }
    puthelp "${line}\017"
}

proc ::ffxinfo::recipient_ok {record} {
    set chan [dict get $record chan]
    set nick [dict get $record nick]
    expr {[info_enabled $chan] && [onchan $nick $chan] &&
          [getchanhost $nick $chan] eq [dict get $record host]}
}

proc ::ffxinfo::info_request {nick host hand chan text} {
    variable state
    variable mode
    variable request
    variable next_info
    variable info_timeout
    variable info_cooldown
    variable services
    variable software

    if {![info_enabled $chan] || [isbotnick $nick] ||
        $host eq "" || ![onchan $nick $chan] ||
        [getchanhost $nick $chan] ne $host} { return 0 }
    set target [string trim $text]
    set ischannel [string match "#*" $target]
    if {$ischannel} {
        if {![regexp {^#[^ ,:\x00-\x20\x7f*?]{1,79}$} $target]} { return 0 }
    } elseif {![regexp {^[A-Za-z0-9_\[\]\\`^{}|\-]{1,64}$} $target]} {
        return 0
    }

    set now [clock seconds]
    if {[dict size $request] || $now < $next_info} { return 0 }
    set next_info [expr {$now + $info_cooldown}]

    if {$state ne "COMPLETE"} {
        reply $nick "Service lookup unavailable. Detection: $state."
        return 0
    }
    if {$mode eq "CSERVICE"} {
        set service X
        set command [expr {$ischannel ? "CHANINFO" : "INFO"}]
    } elseif {$mode eq "SERVICES"} {
        set service [expr {$ischannel ? "ChanServ" : "NickServ"}]
        set command INFO
    } else {
        return 0
    }
    if {![trusted $service]} {
        reply $nick "Service identity is not configured as trusted. Contact a bot owner."
        return 0
    }

    set request [dict create chan $chan nick $nick host $host target $target \
        service $service servicehost [dict get $services $service host] \
        mode $mode ischannel $ischannel started 0 invisible 0 owner_line 0 \
        deadline [expr {$now + $info_timeout}] lines {}]
    # Select full service addressing from DALnet's detected VERSION.
    # The known raw 312 server is also sufficient when VERSION is unavailable.
    set destination $service
    if {$mode eq "SERVICES" &&
        ($software eq "DALnet Services" ||
         [string equal -nocase [dict get $services $service server] "services.dal.net"])} {
        set destination "$service@services.dal.net"
    }
    if {[catch {
        request_timer $info_timeout request_timeout
        putserv "PRIVMSG $destination :$command $target"
    }]} {
        request_cancel
        reply $nick "Could not start the INFO lookup."
    }
    return 0
}

proc ::ffxinfo::collect {text} {
    variable request
    variable info_limit
    set lines [dict get $request lines]
    if {[llength $lines] < $info_limit && $text ni $lines} {
        dict lappend request lines $text
    }
}

proc ::ffxinfo::request_finish {success} {
    variable request
    if {![dict size $request]} { return }
    set record $request
    request_cancel

    if {![recipient_ok $record] || ![online]} { return }
    set nick [dict get $record nick]
    if {!$success || ![llength [dict get $record lines]]} {
        reply $nick "No complete INFO reply received. Please try again later."
        return
    }
    foreach line [dict get $record lines] {
        reply $nick $line
    }
}

proc ::ffxinfo::request_timeout {} {
    # Never present a partially collected service transaction as complete.
    request_finish 0
}

proc ::ffxinfo::quiet_finish {} {
    variable request
    # GNUWorld has no explicit terminator in the observed replies.
    if {![dict size $request]} { return }
    request_finish [expr {[dict get $request invisible] || [llength [dict get $request lines]] > 1}]
}

proc ::ffxinfo::quiet_timer {} {
    variable request
    variable info_quiet
    set remaining [expr {[dict get $request deadline] - [clock seconds]}]
    if {$remaining <= $info_quiet} {
        request_timer [expr {max(1,$remaining)}] request_timeout
    } else {
        request_timer $info_quiet quiet_finish
    }
}

# Match only negative responses explicitly naming the requested entity.
# Other service errors are handled by timeout, never echoed as raw notices.
proc ::ffxinfo::negative {line target} {
    # Observed GNUWorld and DALnet negative replies. Match the complete
    # requested target, including any punctuation within a channel name.
    if {[regexp -nocase {^I don't know who +([^ ]+) +is[.!]?$} $line -> subject] ||
        [regexp -nocase {^The (?:channel|nickname) +([^ ]+) +(?:is not registered|doesn't appear to be registered)[.!]?$} $line -> subject]} {
        return [rfcequal $subject $target]
    }
    if {[regexp -nocase {^(?:Nickname|Nick|Channel|User(?:name)?|Account) +([^ ]+) +(?:is not registered|is not known|does not exist|not found)[.!]?$} $line -> subject] ||
        [regexp -nocase {^([^ ]+) +(?:is not registered|is not known|does not exist|not found)[.!]?$} $line -> subject] ||
        [regexp -nocase {^(?:No such (?:nickname|nick|user|channel|account)|Could not find (?:user|channel)) *:? +([^ ]+)[.!]?$} $line -> subject]} {
        return [rfcequal [string trimright $subject ".!"] $target]
    }
    return 0
}

proc ::ffxinfo::not_found {} {
    variable request
    set target [dict get $request target]
    if {[dict get $request ischannel]} {
        collect "Channel $target is not registered or not found."
    } elseif {[dict get $request mode] eq "CSERVICE"} {
        collect "Username $target is not registered or it is an IRC Nickname instead of X Username."
    } else {
        collect "Nickname $target is not registered or not found."
    }
    request_finish 1
}

proc ::ffxinfo::parse_services {line} {
    variable request
    variable include_addresses
    set target [dict get $request target]
    set service [dict get $request service]

    if {[regexp -nocase {^Info for +([^ :]+):$} $line -> subject]} {
        if {![rfcequal $target $subject]} {
            if {[dict get $request started]} { request_finish 0 }
            return
        }
        if {[dict get $request started]} { request_finish 0; return }
        dict set request started 1
        collect "Info for $subject:"
        return
    }
    if {[negative $line $target]} {
        not_found
        return
    }
    if {![dict get $request started]} { return }
    if {[string equal -nocase $line {*** End of Info ***}]} {
        request_finish 1
        return
    }

    if {$service eq "NickServ"} {
        if {[string equal -nocase $line {This nick will not expire.}]} {
            collect "This nick will not expire."
            return
        }
        set labels [dict create "last seen time" "Last seen time" \
            "time registered" "Time registered" "time now" "Time now" \
            url URL options Options]
        if {$include_addresses} { dict set labels "last seen address" "Last seen address" }
    } else {
        set labels [dict create founder Founder "mode lock" "Mode Lock" \
            description Description options Options "memo level" "Memo Level" \
            registered Registered "last opping" "Last opping" url URL]
    }
    if {![regexp {^([^:]+): *(.*)$} $line -> label value]} { return }
    set label [string tolower [string trim $label]]
    if {![dict exists $labels $label] || $value eq ""} { return }
    if {$label eq "founder" && !$include_addresses} {
        set value [lindex [regexp -all -inline {\S+} $value] 0]
    }
    # Hidden channel keys are usually masked, but never relay a parameter
    # attached to +k in Mode Lock, even for an authenticated bot.
    if {$label eq "mode lock"} {
        set value [lindex [regexp -all -inline {\S+} $value] 0]
    }
    collect "[dict get $labels $label]: $value"
}

proc ::ffxinfo::parse_x {line} {
    variable request
    set target [dict get $request target]
    set ischannel [dict get $request ischannel]

    if {[negative $line $target]} {
        not_found
        return
    }
    if {$ischannel} {
        if {[regexp -nocase {^(#[^ ]+) +is registered by:$} $line -> subject]} {
            if {![rfcequal $target $subject]} {
                if {[dict get $request started]} { request_finish 0 }
                return
            }
            if {[dict get $request started]} { request_finish 0; return }
            dict set request started 1
            collect "$subject is registered by:"
            quiet_timer
            return
        }
        if {![dict get $request started]} { return }
        if {![dict get $request owner_line] &&
            [regexp -nocase {^([^ ]+) +[-] +last seen: +(.+)$} $line -> founder seen] &&
            [regexp {^[A-Za-z0-9_\[\]\\`^{}|\-]{1,64}$} $founder]} {
            dict set request owner_line 1
            collect "Founder: $founder"
            collect "Last seen: $seen"
            quiet_timer
        } elseif {[regexp -nocase {^(Description|URL): *(.*)$} $line -> label value]} {
            collect "$label: $value"
            quiet_timer
        }
    } else {
        if {[regexp -nocase {^Information about: +([^ ]+)(?: +(.*))?$} $line -> subject details]} {
            if {![rfcequal $target $subject]} {
                if {[dict get $request started]} { request_finish 0 }
                return
            }
            if {[dict get $request started]} { request_finish 0; return }
            dict set request started 1
            if {[string match -nocase "*Unable to view user details (Invisible)*" $details]} {
                dict set request invisible 1
                collect "Information about: $subject - Unable to view user details (Invisible)"
            } else {
                collect "Information about: $subject"
            }
            quiet_timer
            return
        }
        if {![dict get $request started]} { return }
        if {[regexp -nocase {^Flags set: *(.*)$} $line -> flags]} {
            set parts {}
            if {[regexp -nocase {(^|[ ,])INVISIBLE([ ,]|$)} $flags]} {
                dict set request invisible 1
                lappend parts "Flags: INVISIBLE"
            }
            if {[regexp -nocase {(^|[ ,])LANG=([A-Za-z]{2,8})([ ,]|$)} $flags -> before lang after]} {
                lappend parts "Language: [string toupper $lang]"
            }
            if {[llength $parts]} { collect [::join $parts " | "]; quiet_timer }
        }
        # Additional visible-account fields are locked until their format
        # and public visibility have been tested. No unfiltered X output.
    }
}

proc ::ffxinfo::service_notice {nick uhost hand text dest} {
    variable request
    variable state
    if {$state ne "COMPLETE" || ![dict size $request] || ![isbotnick $dest] ||
        ![rfcequal $nick [dict get $request service]] ||
        $uhost ne [dict get $request servicehost] ||
        ![trusted [dict get $request service]]} { return 0 }

    if {![recipient_ok $request]} { request_cancel; return 0 }
    if {[clock seconds] >= [dict get $request deadline]} {
        request_timeout
        return 0
    }
    set line [notice_text $text]
    if {[dict get $request mode] eq "CSERVICE"} {
        parse_x $line
    } else {
        parse_services $line
    }
    # Preserve the normal Eggdrop handling and logging of the notice.
    return 0
}

setudef flag ffxinfo
catch {unbind pub - !info ::ffxinfo::info_request}
bind pub - !info ::ffxinfo::info_request
catch {unbind notc - * ::ffxinfo::service_notice}
bind notc - * ::ffxinfo::service_notice

# On first load into an already connected bot, detect without a restart.
if {!$::ffxinfo::initialized} {
    set ::ffxinfo::initialized 1
    ::ffxinfo::start $::ffxinfo::startup_delay
}
putlog "FFX Services Info v0.1.0-alpha loaded (detection and INFO)."
