# FFX AutoLimit System - v0.1.0-alpha
# FFX PROJECTS | IRCHISTORY.EU
# Integrated AutoLimit engine for Eggdrop 1.10.x / Tcl 8.6.
# Disabled per channel by default. Only enable on channels you administer.
# Preview is still read-only; the scheduler can request real MODE +l.
# Each channel owns its own native Eggdrop settings; unset values use defaults.
# Load before the saved channel configuration on each restart.
# Partyline (global owner/master): .ffxlimitcheck #channel ?simulated-user-count?
# A simulated count is for testing only; the channel must exist in the bot.

namespace eval ::ffxautolimit {
    variable version "0.1.0-alpha"
    variable defaults [dict create mode fixed fixed 10 percent 20 minlimit 10 maxlimit 0 minbuffer 2 period 60 debounce 10 cooldown 30 updelta 5 downdelta 5 flood 1 floodjoins 5 floodwindow 10 freeze 120 override pause overridetime 300 disable keep role primary loglevel normal]
    variable intmax 2147483647
}

# Strict decimal parsing (leading zeroes do not mean octal).
proc ::ffxautolimit::uint {value name min max} {
    set value [string trim $value]
    if {![regexp {^[0-9]+$} $value] || [string length $value] > 32} {
        error "$name must be a decimal integer"
    }
    set value [string trimleft $value 0]
    if {$value eq ""} { set value 0 }
    if {$value < $min || $value > $max} {
        error "$name must be between $min and $max"
    }
    return $value
}

proc ::ffxautolimit::validate {cfg} {
    variable intmax
    set mode [string tolower [string trim [dict get $cfg mode]]]
    if {$mode ni {fixed percent hybrid}} {
        error "mode must be fixed, percent or hybrid"
    }
    dict set cfg mode $mode
    foreach {key min max} [list fixed 2 $intmax percent 1 100 minlimit 1 $intmax maxlimit 0 $intmax minbuffer 2 $intmax period 10 3600 debounce 1 120 cooldown 1 600 updelta 1 $intmax downdelta 1 $intmax flood 0 1 floodjoins 2 1000 floodwindow 1 300 freeze 1 3600 overridetime 1 3600] {
        dict set cfg $key [uint [dict get $cfg $key] $key $min $max]
    }
    foreach {k allowed} {override {enforce pause manual} disable {keep remove restore} role {primary standby} loglevel {errors normal debug}} {
        set v [string tolower [string trim [dict get $cfg $k]]]
        if {$v ni $allowed} {error "$k must be one of: [join $allowed {, }]"}
        dict set cfg $k $v
    }
    set maximum [dict get $cfg maxlimit]
    if {$maximum != 0 && $maximum < [dict get $cfg minlimit]} {
        error "maxlimit must be zero (unlimited) or at least minlimit"
    }
    return $cfg
}

proc ::ffxautolimit::settings {chan} {
    variable defaults
    if {![validchan $chan]} {
        error "channel is not configured in this Eggdrop"
    }
    set cfg $defaults
    dict for {key default} $defaults {
        set value [channel get $chan ffxal-$key]
        if {$value ne ""} {
            dict set cfg $key $value
        }
    }
    dict set cfg enabled [expr {[channel get $chan ffxautolimit] ? 1 : 0}]
    return [validate $cfg]
}

# Pure calculation: no calls to Eggdrop and no side effects.
proc ::ffxautolimit::calculate {users cfg} {
    variable intmax
    set users [uint $users users 0 $intmax]
    set cfg [validate $cfg]
    set fixed [dict get $cfg fixed]
    set percent [dict get $cfg percent]
    set percentageBuffer [expr {($users * $percent + 99) / 100}]
    switch -- [dict get $cfg mode] {
        fixed   { set buffer $fixed }
        percent { set buffer $percentageBuffer }
        hybrid  { set buffer [expr {max($fixed, $percentageBuffer)}] }
    }
    set minbuffer [dict get $cfg minbuffer]
    set buffer [expr {max($buffer, $minbuffer)}]
    set desired [expr {max($users + $buffer, [dict get $cfg minlimit])}]
    set maximum [dict get $cfg maxlimit]
    set target $desired
    if {$maximum > 0 && $target > $maximum} {
        set target $maximum
    }
    if {$target > $intmax} {
        error "calculated target exceeds supported integer range"
    }
    set free [expr {$target - $users}]
    return [dict create users $users buffer $buffer desired $desired target $target free $free capped [expr {$target < $desired}] safe [expr {$free >= $minbuffer}]]
}

# Read-only diagnostic. Only a global owner or master may invoke it.
proc ::ffxautolimit::dcc_check {hand idx text} {
    variable version
    if {![matchattr $hand n] && ![matchattr $hand m]} {
        putdcc $idx "FFX AutoLimit: access denied."
        return 0
    }

    set args [regexp -all -inline {\S+} [string trim $text]]
    if {[llength $args] < 1 || [llength $args] > 2} {
        putdcc $idx "Usage: .ffxlimitcheck #channel ?simulated-user-count?"
        return 0
    }
    set chan [lindex $args 0]

    if {[catch {settings $chan} cfg]} {
        putdcc $idx "FFX AutoLimit: invalid settings: $cfg"
        return 0
    }
    set enabled [expr {[dict get $cfg enabled] ? "ON" : "OFF"}]
    set maximum [dict get $cfg maxlimit]
    if {$maximum == 0} { set maximum "unlimited" }
    putdcc $idx "FFX AutoLimit v$version | $chan | PREVIEW ONLY"
    putdcc $idx "Enabled: $enabled | Mode: [dict get $cfg mode] | Fixed: [dict get $cfg fixed] | Percent: [dict get $cfg percent]%"
    putdcc $idx "Min limit: [dict get $cfg minlimit] | Max limit: $maximum | Min buffer: [dict get $cfg minbuffer]"

    if {[llength $args] == 2} {
        set users [lindex $args 1]
        set source simulation
    } else {
        if {![botonchan $chan]} {
            putdcc $idx "Bot is not on $chan. Use an explicit count for simulation."
            return 0
        }
        set users [llength [chanlist $chan]]
        set source "observed chanlist (includes bot; may not be fully synchronized)"
    }
    if {[catch {calculate $users $cfg} result]} {
        putdcc $idx "FFX AutoLimit: $result"
        return 0
    }
    putdcc $idx "Users: [dict get $result users] ($source) | Buffer: [dict get $result buffer]"
    putdcc $idx "Desired: [dict get $result desired] | Target: [dict get $result target] | Free slots: [dict get $result free]"
    if {[dict get $result capped]} {
        putdcc $idx "WARNING: target capped by configured maximum."
    }
    if {![dict get $result safe]} {
        putdcc $idx "WARNING: target cannot satisfy the configured minimum buffer."
    }
    putdcc $idx "No channel modes changed by this preview."
    return 0
}

# Register native user-defined settings at each load/rehash.
# String values distinguish an unset value from an explicit zero.
setudef flag ffxautolimit
foreach key {mode fixed percent minlimit maxlimit minbuffer period debounce cooldown updelta downdelta flood floodjoins floodwindow freeze override overridetime disable role loglevel} {
    setudef str ffxal-$key
}

# Replace this exact diagnostic bind on rehash, without duplicates.
catch {unbind dcc - ffxlimitcheck ::ffxautolimit::dcc_check}
bind dcc - ffxlimitcheck ::ffxautolimit::dcc_check


# Scheduler: one Eggdrop timer, independent timestamps per channel.
# Cold loads deliberately wait for got-chanlist before changing channel modes.
namespace eval ::ffxautolimit {
    if {![info exists state]} { variable state [dict create] }
    variable recovery 15
    # Optional separate file; empty = disabled. Native Eggdrop logs are used.
    variable separate_log ""
}
proc ::ffxautolimit::key {chan} { return [string tolower $chan] }
proc ::ffxautolimit::getstate {chan field default} {
    variable state
    set k [key $chan]
    if {[dict exists $state $k $field]} {return [dict get $state $k $field]}
    return $default
}
proc ::ffxautolimit::setstate {chan field value} {
    variable state
    dict set state [key $chan] $field $value
}
proc ::ffxautolimit::forget {chan} {
    variable state
    set k [key $chan]
    # Membership and MODE ownership are no longer reliable after a disconnect
    # or self-PART. Retain only session safety windows, never mode ownership.
    set retained [dict create]
    foreach field {manualuntil manualpaused freezeuntil lastsend manualchanged} {
        if {[dict exists $state $k $field]} {
            dict set retained $field [dict get $state $k $field]
        }
    }
    dict unset state $k
    if {[dict size $retained]} {dict set state $k $retained}
}
proc ::ffxautolimit::emit {chan severity message} {
    variable separate_log
    set level normal
    catch {set level [string tolower [channel get $chan ffxal-loglevel]]}
    if {$level eq "errors" && $severity ni {error warning}} {return}
    if {$severity eq "debug" && $level ne "debug"} {return}
    set line "FFX AutoLimit | $chan | $message"
    putlog $line
    if {$separate_log ne ""} {
        catch {
            set fd [open $separate_log a]
            try {puts $fd "[clock format [unixtime] -format {%Y-%m-%d %H:%M:%S}] $line"} finally {close $fd}
        }
    }
}
proc ::ffxautolimit::status {chan value {log 0}} {
    set old [getstate $chan status {}]
    setstate $chan status $value
    if {$log && $old ne $value} {emit $chan warning $value}
}
proc ::ffxautolimit::disconnect {event args} {
    variable state
    foreach k [dict keys $state] {forget $k}
}
proc ::ffxautolimit::synced {event chan} {
    variable recovery
    if {![validchan $chan]} {return}
    set now [unixtime]
    setstate $chan ready 1
    setstate $chan hold [expr {$now + $recovery}]
    setstate $chan due [expr {$now + $recovery}]
    status $chan SYNCED
}
# Parse only the well-known key/limit arguments; unknown parameterized modes
# deliberately fail closed instead of guessing at the +l value.
proc ::ffxautolimit::parsemode {raw} {
    set pieces [regexp -all -inline {\S+} $raw]
    set modes [lindex $pieces 0]
    if {![regexp {^\+[A-Za-z]*$} $modes]} {error "channel modes not synchronized"}
    if {[regexp {[Dd]} $modes]} {error "possible auditorium/hidden-user mode"}
    set pos 1
    set current 0
    foreach mode [split [string range $modes 1 end] {}] {
        switch -- $mode {
            k {
                if {$pos >= [llength $pieces]} {error "key parameter missing"}
                incr pos
            }
            l {
                if {$pos >= [llength $pieces]} {error "limit parameter missing"}
                set current [uint [lindex $pieces $pos] limit 1 2147483647]
                incr pos
            }
        }
    }
    if {$pos != [llength $pieces]} {error "unrecognized channel mode parameters"}
    return $current
}
proc ::ffxautolimit::needschange {users current result cfg} {
    set target [dict get $result target]
    if {$current == $target} {return 0}
    if {$current == 0} {return 1}
    set upper [dict get $cfg maxlimit]
    if {$current < [dict get $cfg minlimit] || ($upper > 0 && $current > $upper)} {return 1}
    if {$target > $current} {
        if {$current - $users < [dict get $cfg minbuffer]} {return 1}
        return [expr {$target - $current >= [dict get $cfg updelta]}]
    }
    return [expr {$current - $target >= [dict get $cfg downdelta]}]
}
proc ::ffxautolimit::evaluate {chan cfg now} {
    if {![dict get $cfg enabled]} {status $chan DISABLED; return}
    if {[dict get $cfg role] eq "standby"} {status $chan STANDBY; return}
    if {[blocked $chan $now]} {return}
    if {![getstate $chan ready 0]} {status $chan WAIT_SYNC; return}
    if {![botonchan $chan]} {forget $chan; return}
    if {![botisop $chan]} {status $chan NO_OP; return}
    set hold [getstate $chan hold 0]
    if {$now < $hold} {
        setstate $chan due $hold
        status $chan RECOVERY_WAIT
        return
    }
    set configuredModes [lindex [regexp -all -inline {\S+} [channel get $chan chanmode]] 0]
    if {[string first l $configuredModes] >= 0} {
        status $chan NATIVE_LIMIT_POLICY_CONFLICT 1
        return
    }
    if {[catch {parsemode [getchanmode $chan]} current]} {
        status $chan "MODE_UNSAFE: $current" 1
        return
    }
    set members [chanlist $chan]
    if {[llength $members] < 1} {status $chan WAIT_SYNC; return}
    foreach nick $members {
        if {[onchansplit $nick $chan]} {status $chan NETSPLIT_WAIT 1; return}
    }
    set users [llength $members]
    set result [calculate $users $cfg]
    emit $chan debug "Calculated users=$users current=$current target=[dict get $result target]."
    if {![dict get $result safe]} {status $chan UNSAFE_MAXIMUM 1; return}
    if {![needschange $users $current $result $cfg]} {
        status $chan STABLE
        return
    }
    set nextsend [expr {[getstate $chan lastsend 0] + [dict get $cfg cooldown]}]
    if {$now < $nextsend} {
        setstate $chan due $nextsend
        status $chan COOLDOWN
        return
    }
    set target [dict get $result target]
    # Capture original limit only immediately before the first managed write.
    if {[getstate $chan original -1] == -1} {setstate $chan original $current}
    # Re-check all guards before queueing.
    if {![botonchan $chan] || ![botisop $chan] || ![channel get $chan ffxautolimit]} {return}
    pushmode $chan +l $target
    setstate $chan lastsend $now
    setstate $chan requested $target
    status $chan "REQUESTED +l $target"
    emit $chan normal "Requested +l $target (users=$users previous=$current)."
}
proc ::ffxautolimit::tick_channel {chan now} {
    if {![botonchan $chan]} {forget $chan; return}
    observe $chan
    if {![channel get $chan ffxautolimit]} {
        if {[getstate $chan active 0]} {
            setstate $chan active 0
            if {![catch {settings $chan} cfg]} {disable_action $chan $cfg $now}
            clear_ownership $chan
        }
        setstate $chan due 0
        setstate $chan periodic 0
        status $chan DISABLED
        return
    }
    set cfg [settings $chan]
    setstate $chan active 1
    if {[dict get $cfg role] eq "standby"} {
        clear_ownership $chan
        status $chan STANDBY
        return
    }
    if {![getstate $chan ready 0]} {status $chan WAIT_SYNC; return}
    if {[blocked $chan $now]} {return}
    set due [getstate $chan due 0]
    set periodic [getstate $chan periodic 0]
    if {$periodic == 0} {set periodic $now}
    # A pending JOIN/PART debounce also prevents the periodic check racing it.
    if {$due > 0 && $now < $due} {return}
    if {$due == 0 && $now < $periodic} {return}
    setstate $chan due 0
    setstate $chan periodic [expr {$now + [dict get $cfg period]}]
    evaluate $chan $cfg $now
}
proc ::ffxautolimit::tick {} {
    variable state
    set now [unixtime]
    set known [dict create]
    foreach chan [channels] {
        dict set known [key $chan] 1
        if {[catch {tick_channel $chan $now} err]} {
            # Never log native mode strings or channel keys.
            status $chan "ERROR: check channel configuration" 1
        }
    }
    foreach k [dict keys $state] {
        if {![dict exists $known $k]} {dict unset state $k}
    }
}
proc ::ffxautolimit::schedule {chan} {
    if {![validchan $chan] || ![channel get $chan ffxautolimit]} {return}
    if {[catch {settings $chan} cfg]} {status $chan INVALID_SETTINGS 1; return}
    set now [unixtime]
    set due [expr {max([getstate $chan hold 0], [getstate $chan manualuntil 0], [getstate $chan freezeuntil 0], $now + [dict get $cfg debounce])}]
    setstate $chan due $due
}
proc ::ffxautolimit::join_event {nick uhost hand chan} {
    if {[isbotnick $nick]} {forget $chan; return}
    record_join $chan
    schedule $chan
}
proc ::ffxautolimit::rejoin_event {nick uhost hand chan} {
    # Netsplit returns are not new JOINs for flood accounting.
    schedule $chan
}
proc ::ffxautolimit::part_event {nick uhost hand chan args} {
    if {[isbotnick $nick]} {forget $chan; return}
    schedule $chan
}
proc ::ffxautolimit::kick_event {nick uhost hand chan target reason} {
    if {[isbotnick $target]} {forget $chan; return}
    schedule $chan
}
# Independently tracked override and flood windows; recovery never shortens them.
proc ::ffxautolimit::blocked {chan now} {
    if {[getstate $chan manualpaused 0] || $now < [getstate $chan manualuntil 0]} {
        status $chan MANUAL_OVERRIDE
        return 1
    }
    if {$now < [getstate $chan freezeuntil 0]} {
        status $chan FLOOD_FREEZE
        return 1
    }
    return 0
}
proc ::ffxautolimit::record_join {chan} {
    if {![validchan $chan] || ![channel get $chan ffxautolimit]} {return}
    if {[catch {settings $chan} cfg] || ![dict get $cfg flood]} {return}
    set now [unixtime]
    set recent {}
    foreach stamp [getstate $chan joins {}] {
        if {$stamp > $now - [dict get $cfg floodwindow]} {lappend recent $stamp}
    }
    lappend recent $now
    # Bound memory even on very large channels.
    set threshold [dict get $cfg floodjoins]
    set recent [lrange $recent end-[expr {$threshold-1}] end]
    setstate $chan joins $recent
    if {[llength $recent] >= $threshold} {
        if {$now >= [getstate $chan freezeuntil 0]} {
            emit $chan warning "JOIN flood detected; freeze [dict get $cfg freeze]s."
        }
        setstate $chan freezeuntil [expr {$now + [dict get $cfg freeze]}]
        status $chan FLOOD_FREEZE
    }
}
proc ::ffxautolimit::clear_ownership {chan} {
    setstate $chan requested 0
    setstate $chan owned 0
    setstate $chan original -1
    setstate $chan manualchanged 0
}
proc ::ffxautolimit::observe {chan} {
    set pending [getstate $chan requested 0]
    if {$pending == 0} {return}
    if {[catch {parsemode [getchanmode $chan]} current]} {return}
    if {$current == $pending} {
        setstate $chan owned $current
        setstate $chan requested 0
    }
}
proc ::ffxautolimit::disable_action {chan cfg now} {
    set policy [dict get $cfg disable]
    if {$policy eq "keep"} {return}
    set owned [getstate $chan owned 0]
    # Never remove/restore a limit not demonstrably managed by this bot.
    if {[dict get $cfg role] eq "standby" || !$owned || [getstate $chan manualchanged 0] ||
        ![getstate $chan ready 0] || ![botisop $chan] || [blocked $chan $now] ||
        $now < [getstate $chan hold 0]} {
        emit $chan warning "Disable policy $policy skipped: ownership or safety guard."
        return
    }
    if {[catch {parsemode [getchanmode $chan]} current] || $current != $owned} {
        emit $chan warning "Disable policy $policy skipped: current limit is not owned."
        return
    }
    set policyModes [lindex [regexp -all -inline {\S+} [channel get $chan chanmode]] 0]
    if {[string first l $policyModes] >= 0} {return}
    set members [chanlist $chan]
    if {[llength $members] < 1} {return}
    foreach nick $members {if {[onchansplit $nick $chan]} {return}}
    set original [getstate $chan original -1]
    if {$policy eq "restore" && ($original < 0 ||
        ($original > 0 && $original < [llength $members] + [dict get $cfg minbuffer]))} {
        emit $chan warning "Restore skipped: original limit is unknown or unsafe."
        return
    }
    if {$policy eq "remove" || $original == 0} {
        pushmode $chan -l
        emit $chan normal "Requested -l on disable ($policy)."
    } elseif {$original != $current} {
        pushmode $chan +l $original
        emit $chan normal "Requested original +l $original on disable."
    }
}
proc ::ffxautolimit::manual_change {chan} {
    if {![channel get $chan ffxautolimit]} {return}
    setstate $chan manualchanged 1
    setstate $chan owned 0
    setstate $chan requested 0
    if {[catch {settings $chan} cfg]} {return}
    switch -- [dict get $cfg override] {
        enforce {
            setstate $chan manualpaused 0
            setstate $chan manualuntil 0
        }
        pause {
            setstate $chan manualpaused 0
            setstate $chan manualuntil [expr {[unixtime] + [dict get $cfg overridetime]}]
            status $chan MANUAL_OVERRIDE
            emit $chan normal "Manual override: paused [dict get $cfg overridetime]s."
        }
        manual {
            setstate $chan manualuntil 0
            setstate $chan manualpaused 1
            status $chan MANUAL_OVERRIDE
            emit $chan normal "Manual override: awaiting explicit resume."
        }
    }
}
proc ::ffxautolimit::mode_event {nick uhost hand chan change target} {
    variable recovery
    if {$change eq "+o" && [isbotnick $target]} {
        setstate $chan hold [expr {[unixtime] + $recovery}]
        schedule $chan
    } elseif {$change eq "-o" && [isbotnick $target]} {
        status $chan NO_OP
    } elseif {$change in {+l -l}} {
        if {![isbotnick $nick] || ![getstate $chan requested 0] ||
            ($target ne "" && $target ne [getstate $chan requested 0]) || $change eq "-l"} {
            manual_change $chan
        }
        schedule $chan
    } elseif {$change in {+D -D +d -d}} {
        schedule $chan
    }
}
proc ::ffxautolimit::resume {chan} {
    setstate $chan manualpaused 0
    setstate $chan manualuntil 0
    setstate $chan due 0
    schedule $chan
    if {[channel get $chan ffxautolimit]} {
        status $chan CHECK_SCHEDULED
    } else {
        status $chan DISABLED
    }
}
# Render current configuration and active protection instead of a potentially
# stale last-scheduler state when two commands arrive within the same second.
proc ::ffxautolimit::display_state {chan cfg now} {
    if {![dict get $cfg enabled]} {return DISABLED}
    if {[dict get $cfg role] eq "standby"} {return STANDBY}
    if {![getstate $chan ready 0] || ![botonchan $chan]} {return WAIT_SYNC}
    if {![botisop $chan]} {return NO_OP}
    if {[getstate $chan manualpaused 0] || $now < [getstate $chan manualuntil 0]} {return MANUAL_OVERRIDE}
    if {$now < [getstate $chan freezeuntil 0]} {return FLOOD_FREEZE}
    if {$now < [getstate $chan hold 0]} {return RECOVERY_WAIT}
    set last [getstate $chan status CHECK_SCHEDULED]
    if {$last in {DISABLED STANDBY MANUAL_OVERRIDE FLOOD_FREEZE WAIT_SYNC NO_OP RECOVERY_WAIT}} {return CHECK_SCHEDULED}
    return $last
}
proc ::ffxautolimit::dcc_status {hand idx text} {
    if {![matchattr $hand n] && ![matchattr $hand m]} {putdcc $idx "FFX AutoLimit: access denied."; return 0}
    set chan [string trim $text]
    if {![validchan $chan]} {putdcc $idx "Usage: .ffxlimitstatus #channel"; return 0}
    if {[catch {settings $chan} cfg]} {putdcc $idx "FFX AutoLimit: $cfg"; return 0}
    set current "unknown"
    catch {set current [parsemode [getchanmode $chan]]}
    if {$current eq "0"} {set current "none"}
    set enabled [expr {[dict get $cfg enabled] ? "ON" : "OFF"}]
    set now [unixtime]
    putdcc $idx "FFX AutoLimit | $chan | Enabled: $enabled | Current +l: $current"
    putdcc $idx "State: [display_state $chan $cfg $now] | Synced: [getstate $chan ready 0] | Bot op: [botisop $chan]"
    putdcc $idx "Period: [dict get $cfg period]s | Debounce: [dict get $cfg debounce]s | Cooldown: [dict get $cfg cooldown]s | Up/Down delta: [dict get $cfg updelta]/[dict get $cfg downdelta]"
    putdcc $idx "Pending check: [expr {max(0,[getstate $chan due 0]-$now)}]s | Recovery: [expr {max(0,[getstate $chan hold 0]-$now)}]s | Role: [dict get $cfg role]"
    set manual [expr {[getstate $chan manualpaused 0] ? "manual" : "[expr {max(0,[getstate $chan manualuntil 0]-$now)}]s"}]
    putdcc $idx "Override: [dict get $cfg override] | Manual hold: $manual | Flood freeze: [expr {max(0,[getstate $chan freezeuntil 0]-$now)}]s | Disable: [dict get $cfg disable]"
    return 0
}
proc ::ffxautolimit::dcc_run {hand idx text} {
    if {![matchattr $hand n] && ![matchattr $hand m]} {putdcc $idx "FFX AutoLimit: access denied."; return 0}
    set chan [string trim $text]
    if {![validchan $chan]} {putdcc $idx "Usage: .ffxlimitrun #channel"; return 0}
    if {![channel get $chan ffxautolimit]} {putdcc $idx "FFX AutoLimit: disabled on $chan."; return 0}
    if {[catch {settings $chan} cfg]} {putdcc $idx "FFX AutoLimit: $cfg"; return 0}
    if {![getstate $chan ready 0]} {putdcc $idx "FFX AutoLimit: awaiting got-chanlist; rejoin or restart the bot."; return 0}
    schedule $chan
    putdcc $idx "FFX AutoLimit: check scheduled (all safeguards apply)."
    return 0
}
# Shared command parser for Partyline and channel access.
# Global/channel owner or master: write; channel operator: read-only.
proc ::ffxautolimit::access {hand chan {nick ""}} {
    if {$hand ne "*" && $hand ne ""} {
        if {[matchattr $hand n] || [matchattr $hand m] ||
            [matchattr $hand |n $chan] || [matchattr $hand |m $chan]} {return write}
        if {[matchattr $hand |o $chan]} {return read}
    }
    if {$nick ne "" && [isop $nick $chan]} {return read}
    return none
}
proc ::ffxautolimit::summary_lines {chan} {
    set cfg [settings $chan]
    set now [unixtime]
    set enabled [expr {[dict get $cfg enabled] ? "ON" : "OFF"}]
    set current unknown
    catch {set current [parsemode [getchanmode $chan]]}
    if {$current eq "0"} {set current none}
    set manual [expr {[getstate $chan manualpaused 0] ? "manual" : "[expr {max(0,[getstate $chan manualuntil 0]-$now)}]s"}]
    return [list         "FFX AutoLimit | $chan | $enabled | [dict get $cfg role] | +l: $current | [display_state $chan $cfg $now]"         "Mode [dict get $cfg mode] | fixed [dict get $cfg fixed] | percent [dict get $cfg percent]% | min/max [dict get $cfg minlimit]/[dict get $cfg maxlimit] | buffer [dict get $cfg minbuffer]"         "Period/debounce/cooldown [dict get $cfg period]/[dict get $cfg debounce]/[dict get $cfg cooldown]s | Thresholds [dict get $cfg updelta]/[dict get $cfg downdelta]"         "Override [dict get $cfg override] | Hold $manual | Flood [dict get $cfg flood]: [dict get $cfg floodjoins]/[dict get $cfg floodwindow]s | Freeze [expr {max(0,[getstate $chan freezeuntil 0]-$now)}]s | Disable [dict get $cfg disable] | Log [dict get $cfg loglevel]"]
}
proc ::ffxautolimit::manage {hand chan argv {nick ""}} {
    variable defaults
    if {![validchan $chan]} {return [list "FFX AutoLimit: unknown channel."]}
    set access [access $hand $chan $nick]
    if {$access eq "none"} {return [list "FFX AutoLimit: access denied."]}
    set action [string tolower [lindex $argv 0]]
    if {$action eq ""} {set action status}
    if {$action eq "help"} {
        return [list "FFX AutoLimit: status | on | off | resume | run | set <setting> <value>"             "DCC: .ffxlimit #channel <command> | IRC: !ffxlimit <command>"             "Settings: [join [dict keys $defaults] {, }]"]
    }
    if {$action eq "status"} {
        if {[llength $argv] > 1} {return [list "Usage: status"]}
        if {[catch {summary_lines $chan} result]} {return [list "FFX AutoLimit: $result"]}
        return $result
    }
    if {$access ne "write"} {return [list "FFX AutoLimit: read-only access."]}
    switch -- $action {
        on - off {
            if {[llength $argv] != 1} {return [list "Usage: $action"]}
            if {$action eq "on" && [catch {settings $chan} err]} {return [list "FFX AutoLimit: $err"]}
            if {$action eq "on"} {
                channel set $chan +ffxautolimit
                schedule $chan
            } else {
                channel set $chan -ffxautolimit
            }
            if {[catch {savechannels}]} {return [list "FFX AutoLimit: $action applied; channel save failed."]}
            return [list "FFX AutoLimit: $chan $action."]
        }
        resume - run {
            if {[llength $argv] != 1} {return [list "Usage: $action"]}
            if {[catch {settings $chan} err]} {return [list "FFX AutoLimit: $err"]}
            if {![channel get $chan ffxautolimit]} {
                if {$action eq "resume"} {
                    resume $chan
                    return [list "FFX AutoLimit: manual hold cleared; $chan remains OFF."]
                }
                return [list "FFX AutoLimit: disabled on $chan."]
            }
            if {$action eq "resume"} {resume $chan} else {schedule $chan}
            return [list "FFX AutoLimit: check scheduled (safety guards apply)."]
        }
        set {
            if {[llength $argv] != 3} {return [list "Usage: set <setting> <value>"]}
            set k [string tolower [lindex $argv 1]]
            if {![dict exists $defaults $k]} {return [list "FFX AutoLimit: unknown setting."]}
            # Read raw settings, so a valid correction can repair invalid native .chanset values.
            set cfg $defaults
            dict for {name default} $defaults {
                set v [channel get $chan ffxal-$name]
                if {$v ne ""} {dict set cfg $name $v}
            }
            dict set cfg $k [lindex $argv 2]
            if {[catch {validate $cfg} checked]} {return [list "FFX AutoLimit: $checked"]}
            set value [dict get $checked $k]
            channel set $chan ffxal-$k $value
            if {$k eq "role" && $value eq "standby"} {clear_ownership $chan}
            schedule $chan
            if {[catch {savechannels}]} {return [list "FFX AutoLimit: $k=$value applied; channel save failed."]}
            return [list "FFX AutoLimit: $chan $k = $value."]
        }
        default {return [list "FFX AutoLimit: unknown command; use help."]}
    }
}
proc ::ffxautolimit::dcc_manage {hand idx text} {
    set words [regexp -all -inline {\S+} $text]
    if {[llength $words] == 0} {putdcc $idx "Usage: .ffxlimit #channel <command>"; return 0}
    foreach line [manage $hand [lindex $words 0] [lrange $words 1 end]] {
        putdcc $idx $line
    }
    return 0
}
proc ::ffxautolimit::pub_manage {nick uhost hand chan text} {
    set words [regexp -all -inline {\S+} $text]
    # Replies are private notices; no output into the public channel.
    if {[access $hand $chan $nick] eq "none"} {return 0}
    foreach line [manage $hand $chan $words $nick] {puthelp "NOTICE $nick :$line"}
    return 0
}

# Remove only this script's exact binds and scheduler, then install them.
foreach {type mask handler} {
    evnt got-chanlist synced
    evnt disconnect-server disconnect
    join * join_event
    part * part_event
    sign * part_event
    kick * kick_event
    splt * part_event
    rejn * rejoin_event
    mode * mode_event
    dcc ffxlimitstatus dcc_status
    dcc ffxlimitrun dcc_run
    dcc ffxlimit dcc_manage
    pub !ffxlimit pub_manage
} {
    set callback ::ffxautolimit::$handler
    catch {unbind $type - $mask $callback}
    bind $type - $mask $callback
}
catch {killutimer ffxal.tick}
utimer 1 ::ffxautolimit::tick 0 ffxal.tick
putlog "FFX AutoLimit System v$::ffxautolimit::version loaded (integrated controls and enforcement; opt-in per channel)."
