# FFX Channel TimeLimit v0.1.0-alpha
# FFX Projects | IRCHistory.eu | FireFoX
#
# Original time-on-channel limiter (2012): jack3,
# with requirements and contributions from George (cr0ntab).
# Historical reference: http://forum.egghelp.org/viewtopic.php?p=100073#100073
# Modernized implementation by George (aka FireFoX), 2026,
# with the original author's permission, as confirmed by George.
#
# For one configured help channel; opt-in.
# Enable:  .chanset #YourHelpChannel +ffxtimelimit
# Disable: .chanset #YourHelpChannel -ffxtimelimit
# Helper:  .chattr Handle +H   OR   .chattr Handle |+H #YourHelpChannel
# Status:  .ffxtimelimitstatus [nickname] (global owner only)
# Requires Eggdrop 1.10.x / Tcl 8.6. Use one enforcing bot per channel.

namespace eval ::ffxtimelimit {
    variable version "0.1.0-alpha"

    # ---------------- SETTINGS ----------------
    # Replace this example with your actual Help Channel.
    variable help_channel "#YourHelpChannel"
    variable join_seconds 1200
    variable post_voice_seconds 600
    variable warning_seconds 300
    variable ban_minutes 20
    variable helper_flag "H"
    variable kick_reason "Your time in $help_channel has expired."
    variable logging 1
    # ------------------------------------------

    # Runtime only. Never persist sessions or raw credentials.
    variable sessions
    variable op_state
    variable runtime_channel
    variable ready 0
    if {![info exists sessions]} { set sessions {} }
    if {![info exists op_state]} { set op_state -1 }
    if {![info exists runtime_channel]} { set runtime_channel "" }
}

proc ::ffxtimelimit::enabled {chan} {
    variable help_channel
    variable ready
    return [expr {
        $ready && [string equal -nocase $chan $help_channel] &&
        [validchan $chan] && [channel get $chan ffxtimelimit] &&
        [botonchan $chan]
    }]
}

proc ::ffxtimelimit::reset {} {
    variable sessions
    variable op_state
    set sessions {}
    set op_state -1
}

proc ::ffxtimelimit::log {text} {
    variable logging
    if {$logging} { putlog "FFX TimeLimit: $text" }
}

# Exact user@host identity, not a nick and never a broad host-only mask.
proc ::ffxtimelimit::identity {uhost} {
    if {[string length $uhost] > 240 ||
        ![regexp {^[^!@*?,\x00-\x20\x7f]+@[^!@*?,\x00-\x20\x7f]+$} $uhost]} {
        return ""
    }
    return [string tolower $uhost]
}

proc ::ffxtimelimit::helper {hand chan} {
    variable helper_flag
    if {$hand eq "" || $hand eq "*"} { return 0 }
    return [matchattr $hand "+${helper_flag}|+${helper_flag}" $chan]
}

proc ::ffxtimelimit::exempt {nick hand chan} {
    return [expr {[isbotnick $nick] || [helper $hand $chan] || [isvoice $nick $chan]}]
}

proc ::ffxtimelimit::time_text {seconds} {
    set seconds [expr {max(0, $seconds)}]
    set minutes [expr {$seconds / 60}]
    set rest [expr {$seconds % 60}]
    set parts {}
    if {$minutes} { lappend parts "$minutes minute[expr {$minutes == 1 ? "" : "s"}]" }
    if {$rest || !$minutes} { lappend parts "$rest second[expr {$rest == 1 ? "" : "s"}]" }
    return [join $parts " and "]
}

proc ::ffxtimelimit::notice {nick text} {
    puthelp "NOTICE $nick :\[FFX TimeLimit\] $text"
}

proc ::ffxtimelimit::start {nick uhost hand chan seconds kind} {
    variable sessions
    variable warning_seconds
    variable ban_minutes

    set key [identity $uhost]
    if {$key eq ""} {
        log "Skipped $nick on $chan: invalid or unavailable user@host."
        return
    }

    set now [clock seconds]
    dict set sessions $key [dict create \
        mask "*!$uhost" hand $hand deadline [expr {$now + $seconds}] \
        kind $kind warned [expr {$seconds <= $warning_seconds}]]

    if {$kind eq "grace"} {
        notice $nick "Your assistance session has ended. You have [time_text $seconds] to leave $chan. Thank you for visiting."
    } else {
        notice $nick "Welcome to $chan. You may stay for [time_text $seconds]. After that, a temporary $ban_minutes-minute ban will apply."
    }
}

proc ::ffxtimelimit::entry {nick uhost hand chan} {
    variable help_channel
    variable sessions
    variable join_seconds
    variable warning_seconds
    if {![string equal -nocase $chan $help_channel]} { return 0 }
    # Rejoining the help channel ourselves discards stale tracking.
    if {[isbotnick $nick]} {
        reset
        return 0
    }
    if {![enabled $chan]} { return 0 }

    set key [identity $uhost]
    if {$key eq ""} { return 0 }
    if {[exempt $nick $hand $chan]} {
        dict unset sessions $key
        return 0
    }

    if {[dict exists $sessions $key]} {
        # PART, QUIT and NICK must never reset a deadline.
        dict set sessions $key hand $hand
        set remaining [expr {[dict get $sessions $key deadline] - [clock seconds]}]
        if {$remaining <= 0} {
            notice $nick "Your allotted time has expired. Please leave $chan."
        } else {
            notice $nick "Welcome back to $chan. You have [time_text $remaining] left in this session."
            if {$remaining <= $warning_seconds} { dict set sessions $key warned 1 }
        }
        return 0
    }

    start $nick $uhost $hand $chan $join_seconds initial
    return 0
}

# One channel message and one private message per visible global owner,
# once per actual operator-loss incident.
proc ::ffxtimelimit::op_lost {chan} {
    variable op_state
    if {$op_state == 0} { return }
    set op_state 0

    puthelp "PRIVMSG $chan :Hey... hmmm. Where is my @? Bring it back to me! :)"
    set notified {}
    foreach hand [userlist +n] {
        set nick [hand2nick $hand]
        if {$nick eq "" || [isbotnick $nick]} { continue }
        set key [string tolower $nick]
        if {[dict exists $notified $key]} { continue }
        dict set notified $key 1
        puthelp "PRIVMSG $nick :\[FFX TimeLimit\] I've lost my operator status in $chan. Please restore it so I can continue my duties."
    }
    log "Operator status lost on $chan; expired sessions will wait."
}

proc ::ffxtimelimit::mode_event {nick uhost hand chan mode target} {
    variable sessions
    variable op_state
    variable post_voice_seconds

    if {![enabled $chan]} { return 0 }

    if {$mode in {+o -o} && [isbotnick $target]} {
        if {$mode eq "-o"} {
            op_lost $chan
        } else {
            set op_state 1
        }
        return 0
    }

    if {$mode ni {+v -v} || $target eq "" || [isbotnick $target] ||
        ![onchan $target $chan]} { return 0 }

    set targethost [getchanhost $target $chan]
    set key [identity $targethost]
    if {$key eq ""} { return 0 }

    if {$mode eq "+v"} {
        # A new +v always cancels both an initial timer and a grace timer.
        if {[dict exists $sessions $key]} {
            dict unset sessions $key
            notice $target "You have been voiced. Your time limit has been cancelled."
        }
        return 0
    }

    # The -v event itself is authoritative; do not depend on whether
    # Eggdrop has already updated isvoice during this callback.
    set targethand [nick2hand $target $chan]
    if {[helper $targethand $chan]} {
        dict unset sessions $key
        return 0
    }
    start $target $targethost $targethand $chan $post_voice_seconds grace
    return 0
}

# Snapshot once per scan. Nickname changes require no separate timer.
proc ::ffxtimelimit::present {chan} {
    set result {}
    foreach nick [chanlist $chan] {
        if {[isbotnick $nick]} { continue }
        set key [identity [getchanhost $nick $chan]]
        if {$key ne ""} { dict lappend result $key $nick }
    }
    return $result
}

proc ::ffxtimelimit::expire {chan key record members} {
    variable ban_minutes
    variable kick_reason

    # Caller checks privileges too; do not act when no longer able.
    if {![enabled $chan] || ![botisop $chan]} { return 0 }

    # Multiple visible users sharing an exact mask are ambiguous.
    if {[llength $members] > 1} {
        log "Expiry skipped on $chan: multiple members share the exact user@host."
        return 1
    }

    foreach nick $members {
        if {![onchan $nick $chan] ||
            [identity [getchanhost $nick $chan]] ne $key ||
            [exempt $nick [nick2hand $nick $chan] $chan]} {
            log "Expiry skipped on $chan: membership or exemption changed."
            return 1
        }
    }

    set mask [dict get $record mask]
    # Do not overwrite or extend bans owned by an operator or other script.
    if {[isban $mask $chan] || [ischanban $mask $chan]} {
        log "Expiry skipped on $chan: exact ban already exists."
        return 1
    }

    foreach nick $members {
        notice $nick "Your time in $chan has expired. The temporary ban lasts $ban_minutes minutes."
    }

    # Sticky native temporary ban is necessary even if the user left.
    # Eggdrop owns expiry; no second ban-removal timer.
    if {[catch {newchanban $chan $mask FFX-TimeLimit $kick_reason $ban_minutes sticky}]} {
        log "Temporary ban could not be added on $chan."
        return 1
    }

    foreach nick $members {
        if {[onchan $nick $chan] &&
            [identity [getchanhost $nick $chan]] eq $key &&
            ![exempt $nick [nick2hand $nick $chan] $chan]} {
            putkick $chan $nick $kick_reason
        }
    }
    log "Temporary $ban_minutes-minute ban requested on $chan."
    return 1
}

proc ::ffxtimelimit::tick {} {
    variable help_channel
    variable sessions
    variable op_state
    variable warning_seconds

    set chan $help_channel
    if {![enabled $chan]} {
        reset
        return
    }

    set opped [botisop $chan]
    if {!$opped && $op_state == 1} {
        op_lost $chan
    } elseif {$opped} {
        set op_state 1
    } elseif {$op_state == -1} {
        # Initial synchronization without ops is not a deop incident.
        set op_state 0
    }

    if {[dict size $sessions] == 0} { return }
    set visible [present $chan]
    set now [clock seconds]
    # Bound a burst of expired sessions after operator restoration.
    set enforcement_budget 3

    foreach key [dict keys $sessions] {
        set record [dict get $sessions $key]
        set members {}
        if {[dict exists $visible $key]} { set members [dict get $visible $key] }

        set allowed [helper [dict get $record hand] $chan]
        foreach nick $members {
            if {[exempt $nick [nick2hand $nick $chan] $chan]} {
                set allowed 1
                break
            }
        }
        if {$allowed} {
            dict unset sessions $key
            continue
        }

        set remaining [expr {[dict get $record deadline] - $now}]
        if {$remaining <= 0} {
            # Keep expired records while deopped, then recheck on restoration.
            if {$opped && $enforcement_budget > 0 && [expire $chan $key $record $members]} {
                incr enforcement_budget -1
                dict unset sessions $key
            }
            continue
        }

        if {$remaining <= $warning_seconds && ![dict get $record warned] && [llength $members]} {
            foreach nick $members {
                notice $nick "You have [time_text $remaining] left to remain in $chan."
            }
            dict set sessions $key warned 1
        }
    }
}

proc ::ffxtimelimit::status {hand idx text} {
    variable version
    variable help_channel
    variable sessions
    variable join_seconds
    variable post_voice_seconds
    variable ban_minutes

    set chan $help_channel
    set on [enabled $chan]
    set opped [expr {[validchan $chan] && [botonchan $chan] && [botisop $chan]}]
    set pending 0
    foreach record [dict values $sessions] {
        if {[dict get $record deadline] <= [clock seconds]} { incr pending }
    }
    putdcc $idx "FFX Channel TimeLimit v$version | $chan | Enabled and present: [expr {$on ? "YES" : "NO"}] | Bot op: [expr {$opped ? "YES" : "NO"}]"
    putdcc $idx "Initial: ${join_seconds}s | Post-voice: ${post_voice_seconds}s | Ban: ${ban_minutes}m | Sessions: [dict size $sessions] | Expired pending: $pending"

    set nick [string trim $text]
    if {$nick eq ""} { return 0 }
    if {!$on || ![onchan $nick $chan]} {
        putdcc $idx "Nickname is not currently visible in the enabled help channel."
        return 0
    }
    set key [identity [getchanhost $nick $chan]]
    if {[dict exists $sessions $key]} {
        set record [dict get $sessions $key]
        putdcc $idx "$nick | [dict get $record kind] | Remaining: [time_text [expr {[dict get $record deadline] - [clock seconds]}]]"
    } else {
        putdcc $idx "$nick | No active countdown."
    }
    return 0
}

proc ::ffxtimelimit::init {} {
    variable version
    variable help_channel
    variable join_seconds
    variable post_voice_seconds
    variable warning_seconds
    variable ban_minutes
    variable helper_flag
    variable kick_reason
    variable logging
    variable runtime_channel
    variable ready
    set ready 0

    # Bad settings must not create active enforcement.
    if {![regexp {^[#&][^,\x00-\x20\x7f]+$} $help_channel] ||
        ![string is integer -strict $join_seconds] || $join_seconds < 1 ||
        ![string is integer -strict $post_voice_seconds] || $post_voice_seconds < 1 ||
        ![string is integer -strict $warning_seconds] || $warning_seconds < 0 ||
        ![string is integer -strict $ban_minutes] || $ban_minutes < 1 || $ban_minutes > 1440 ||
        ![regexp {^[A-Z]$} $helper_flag] ||
        $kick_reason eq "" || [regexp {[\x00-\x1f\x7f]} $kick_reason] || $logging ni {0 1}} {
        catch {killutimer ffx.timelimit.tick}
        reset
        error "FFX TimeLimit: invalid SETTINGS."
    }

    if {![string equal -nocase $runtime_channel $help_channel]} {
        reset
        set runtime_channel $help_channel
    }

    setudef flag ffxtimelimit
    foreach event {join rejn} {
        catch {unbind $event - * ::ffxtimelimit::entry}
        bind $event - * ::ffxtimelimit::entry
    }
    catch {unbind mode - * ::ffxtimelimit::mode_event}
    bind mode - * ::ffxtimelimit::mode_event
    catch {unbind dcc n ffxtimelimitstatus ::ffxtimelimit::status}
    bind dcc n ffxtimelimitstatus ::ffxtimelimit::status

    catch {killutimer ffx.timelimit.tick}
    utimer 5 [list ::ffxtimelimit::tick] 0 ffx.timelimit.tick
    set ready 1
    putlog "FFX Channel TimeLimit v$version loaded | $help_channel | Initial: ${join_seconds}s | Post-voice: ${post_voice_seconds}s | Ban: ${ban_minutes}m"
}

::ffxtimelimit::init
