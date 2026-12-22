# FFX Whois v0.1.0-alpha
# FFX Projects | IRCHistory.eu | FireFoX
# Historical reference: whois.tcl by Ford_Lawnmower.
# Independent FFX implementation; keeps the original colors and numerics.
#
# Eggdrop 1.10.x / Tcl 8.6
# Enable:  .chanset #channel +whois
# Disable: .chanset #channel -whois
# Usage:   !whois Nickname
# WHOIS results are private NOTICEs; self/bot jokes are public.
# Use only on appropriate channels and non-oper bots.

namespace eval ::ffxwhois {
    # SETTINGS
    variable logo "\017\00304\002\[\00306W\003hois\00304\]\017"
    variable tagf "\017\002"
    variable textf "\017\00304"
    variable timeout 20
    variable cooldown 5

    variable active
    variable next_request
    if {![info exists active]} { set active {} }
    if {![info exists next_request]} { set next_request 0 }
}

proc ::ffxwhois::enabled {chan} {
    expr {[validchan $chan] && [botonchan $chan] && [channel get $chan whois]}
}

proc ::ffxwhois::finish {} {
    variable active
    variable cooldown
    variable next_request
    catch {killutimer ffx.whois.timeout}
    set active {}
    set next_request [expr {[clock seconds] + $cooldown}]
}

proc ::ffxwhois::timed_out {} {
    finish
    putlog "FFX Whois: request timed out."
}

proc ::ffxwhois::request {nick host hand chan text} {
    variable active
    variable timeout
    variable cooldown
    variable next_request

    if {![enabled $chan] || [isbotnick $nick]} { return 0 }
    set target [string trim $text]
    # Exactly one nickname; no wildcard, server argument or comma list.
    if {![regexp {^[A-Za-z0-9_\[\]\\`^{}|\-]{1,64}$} $target]} { return 0 }
    set now [clock seconds]
    if {[llength $active] || $now < $next_request} { return 0 }

    set next_request [expr {$now + $cooldown}]
    if {[rfcequal $target $nick]} {
        puthelp "PRIVMSG $chan :Hmmm $nick why are you trying to /whois yourself? Need reassurance? :P"
        return 0
    }
    if {[isbotnick $target]} {
        puthelp "PRIVMSG $chan :Hmmm $nick i am right here you know! Try /whois $::botnick you may be surprised!!!"
        return 0
    }

    # Remember the requesting user, not just the channel.
    if {$host eq "" || ![onchan $nick $chan] ||
        [getchanhost $nick $chan] ne $host} { return 0 }
    set active [list $chan $target $nick $host]
    if {[catch {
        utimer $timeout [list ::ffxwhois::timed_out] 1 ffx.whois.timeout
        putserv "WHOIS $target"
    }]} {
        finish
        putlog "FFX Whois: request could not be started."
    }
    return 0
}

# Treat everything supplied by the IRC server as data, not Tcl code.
proc ::ffxwhois::clean {value} {
    regsub -all {\x03[0-9]{0,2}(,[0-9]{1,2})?} $value "" value
    regsub -all {[\x00-\x1f\x7f]} $value " " value
    return [string trim $value]
}

proc ::ffxwhois::say {args} {
    variable active
    variable logo
    variable tagf
    variable textf
    lassign $active chan target requester userhost
    # Do not redirect a private result after a nick change, PART or nick reuse.
    if {![enabled $chan] || ![onchan $requester $chan] ||
        [getchanhost $requester $chan] ne $userhost} { return }
    set line $logo
    foreach {label value} $args {
        append line " ${tagf}${label}:${textf} [clean $value]"
    }
    # Keep one IRC line below its wire limit, including multibyte names.
    set prefix "NOTICE $requester :"
    set maxbytes [expr {min(400, 509 - [string length [encoding convertto utf-8 $prefix]])}]
    if {$maxbytes < 1} { return }
    while {[string length [encoding convertto utf-8 $line]] > $maxbytes} {
        set line [string range $line 0 end-1]
    }
    puthelp "${prefix}${line}\017"
}

proc ::ffxwhois::raw {from code text} {
    variable active
    if {[llength $active] != 4} { return 0 }
    lassign $active chan target
    # Raw WHOIS replies begin with recipient and target nick.
    if {![regexp {^([^ ]+) +([^ ]+)(?: +(.*))?$} $text -> recipient subject rest] ||
        ![isbotnick $recipient] || ![rfcequal $target $subject]} {
        return 0
    }

    if {$code eq "318"} {
        finish
        return 0
    }
    if {![enabled $chan]} { return 0 }

    # Separate middle parameters from the IRC trailing parameter.
    set fields {}
    set trailing ""
    if {[string index $rest 0] eq ":"} {
        set trailing [string range $rest 1 end]
    } else {
        set colon [string first " :" $rest]
        if {$colon >= 0} {
            set trailing [string range $rest [expr {$colon + 2}] end]
            set rest [string range $rest 0 [expr {$colon - 1}]]
        }
        set fields [regexp -all -inline {\S+} $rest]
    }

    switch -- $code {
        311 {
            if {[llength $fields] >= 3} {
                lassign $fields ident host
                say Host "$subject ($ident@$host)" Realname $trailing
            }
        }
        312 {
            if {[llength $fields]} { say Server [lindex $fields 0] }
        }
        319 { say Channels $trailing }
        317 {
            lassign $fields idle signon
            if {[regexp {^[0-9]{1,10}$} $idle] &&
                [regexp {^[0-9]{1,10}$} $signon] &&
                ![catch {set connected [ctime $signon]; set idletext [duration $idle]}]} {
                say Connected $connected Idle $idletext
            }
        }
        301 { say Away $trailing }
        307 { say Services "Registered Nick" }
        313 - 310 - 335 - 671 - 320 - 401 {
            if {$trailing ne ""} { say Note $trailing }
        }
    }
    # Never suppress Eggdrop's own processing of a server numeric.
    return 0
}

# Drop any outstanding public request from the earlier dev.1 format.
if {[llength $::ffxwhois::active] == 2} { ::ffxwhois::finish }
setudef flag whois
catch {unbind pub - !whois ::ffxwhois::request}
bind pub - !whois ::ffxwhois::request
foreach numeric {311 312 319 317 313 310 335 301 671 320 401 318 307} {
    catch {unbind raw - $numeric ::ffxwhois::raw}
    bind raw - $numeric ::ffxwhois::raw
}
putlog "FFX Whois v0.1.0-alpha loaded."
