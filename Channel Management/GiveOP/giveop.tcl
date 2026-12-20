	# ============================================================
# FFX PROJECTS | IRCHISTORY.EU
# ============================================================
# Script          : GiveOP - Multi-Channel Operator Management
# Filename        : giveop.tcl
# Developer       : George (aka FireFoX)
# Acknowledgments : Desolator
# Maintainer      : FFX Projects
# Version         : 2.0.0
# Revision Date   : December 2026
# License         : Pending - not cleared for public distribution
# Project Website : https://irchistory.eu
# Developer Site  : https://ffxprojects.site
# GitHub          : https://github.com/FFXProjects/Eggdrop-TCLs
# Target          : Eggdrop 1.10.x / Tcl 8.6+
# ============================================================
#
# New implementation based on functional requirements.
#
# Syntax: !giveop nickname #channel1 #channel2 ...
#         !takeop nickname #channel1 #channel2 ...
#
# FFX Projects - Preserving the past, building the future.
# IRCHistory - Where it all begun... IRC is still here.
#
# ============================================================

namespace eval ::ffx::channelop {
    # START CONFIGURATION
    variable settings [dict create \
        control_channel {#rmmbotlot} \
        trigger {!giveop} \
        take_trigger {!takeop} \
        permission M \
        notify_denied 1 \
        notify_target 1 \
        logging 1]
    # END CONFIGURATION
}

# Validate configuration before installing the command.
proc ::ffx::channelop::check_settings {} {
    variable settings
    if {[dict get $settings permission] ni {M N}} {
        error "FFX GiveOP: permission must be M or N."
    }
    if {![room_name [dict get $settings control_channel]]} {
        error "FFX GiveOP: invalid control channel."
    }
    foreach key {trigger take_trigger} {
        if {![regexp {^![A-Za-z0-9_-]+$} [dict get $settings $key]]} {
            error "FFX GiveOP: invalid $key."
        }
    }
    if {[rfcequal [dict get $settings trigger] [dict get $settings take_trigger]]} {
        error "FFX GiveOP: command triggers must be different."
    }
    foreach key {notify_denied notify_target logging} {
        if {[dict get $settings $key] ni {0 1}} {
            error "FFX GiveOP: $key must be 0 or 1."
        }
    }
}

proc ::ffx::channelop::room_name {value} {
    return [regexp {^[#&][^\x00-\x20\x7f,:]+$} $value]
}

# Accept conventional IRC nicknames, never masks or multi-targets.
proc ::ffx::channelop::nick_name {value} {
    return [regexp {^[A-Za-z_\x5b-\x60\x7b-\x7d][A-Za-z0-9_\x5b-\x60\x7b-\x7d-]*$} $value]
}

proc ::ffx::channelop::say {label destination message {private 0} {status info}} {
    set verb [expr {$private ? "NOTICE" : "PRIVMSG"}]
    switch -- $status {
        success {set color 09}
        error   {set color 04}
        warning {set color 07}
        default {set color 10}
    }
    puthelp "$verb $destination :\003${color}\[$label\]\017 $message"
}

proc ::ffx::channelop::audit {message} {
    variable settings
    if {[dict get $settings logging]} {
        putlog "FFX GiveOP: $message"
    }
}

# Return a channel's configured spelling using IRC case mapping.
proc ::ffx::channelop::configured_room {requested} {
    foreach room [channels] {
        if {[rfcequal $requested $room]} {
            return $room
        }
    }
    return {}
}

# Evaluate a single destination and queue a mode only when eligible.
proc ::ffx::channelop::request_op {target room mode} {
    if {![botonchan $room]} {return absent_bot}
    if {![botisop $room]} {return no_op}
    if {![onchan $target $room]} {return absent_target}
    set has_op [isop $target $room]
    if {$mode eq "+o" && $has_op} {return already_op}
    if {$mode eq "-o" && !$has_op} {return not_op}
    pushmode $room $mode $target
    return queued
}

proc ::ffx::channelop::dispatch_give {nick host handle channel text} {
    return [dispatch +o $nick $host $handle $channel $text]
}

proc ::ffx::channelop::dispatch_take {nick host handle channel text} {
    return [dispatch -o $nick $host $handle $channel $text]
}

proc ::ffx::channelop::dispatch {mode nick host handle channel text} {
    variable settings
    if {![rfcequal $channel [dict get $settings control_channel]]} {
        return 0
    }

    if {$mode eq "+o"} {
        set label GiveOP
        set trigger [dict get $settings trigger]
    } elseif {$mode eq "-o"} {
        set label TakeOP
        set trigger [dict get $settings take_trigger]
    } else {
        return 0
    }

    set flag [dict get $settings permission]
    if {$handle eq "*" || ![validuser $handle] ||
        ![matchattr $handle +$flag]} {
        if {[dict get $settings notify_denied]} {
            say $label $nick "Access denied. You do not have permission to use this command." 1 error
        }
        audit "$label: Access denied for $nick ($handle)."
        return 0
    }

    if {[regexp {[\x00-\x08\x0a-\x1f\x7f]} $text]} {
        say $label $channel "Invalid command parameters." 0 error
        return 0
    }
    set words [regexp -all -inline {\S+} $text]
    if {[llength $words] < 2} {
        say $label $channel "Usage: $trigger <nickname> <channel1> \[channel2 ...\]" 0 error
        return 0
    }
    set target [lindex $words 0]
    if {![nick_name $target]} {
        say $label $channel "Invalid target nickname." 0 error
        return 0
    }

    set queued 0
    set skipped 0
    set visited {}
    foreach requested [lrange $words 1 end] {
        if {![room_name $requested]} {
            say $label $channel "Invalid channel name." 0 error
            incr skipped
            continue
        }
        set duplicate 0
        foreach previous $visited {
            if {[rfcequal $requested $previous]} {
                set duplicate 1
                break
            }
        }
        if {$duplicate} {continue}
        lappend visited $requested

        set room [configured_room $requested]
        if {$room eq ""} {
            say $label $channel "$requested is not a configured channel." 0 error
            incr skipped
            continue
        }

        switch -- [request_op $target $room $mode] {
            queued {
                incr queued
                say $label $channel "$mode queued for \002$target\002 in \002$room\002." 0 success
                audit "$nick ($handle) requested $mode for $target in $room."
                continue
            }
            absent_bot {
                say $label $channel "I am not in $room." 0 error
            }
            no_op {
                say $label $channel "I do not have operator status in $room." 0 error
            }
            absent_target {
                say $label $channel "$target is not in $room." 0 error
                if {$mode eq "+o" && [dict get $settings notify_target]} {
                    say $label $target "$nick tried to give you operator status in $room. Please join the channel." 1 warning
                }
            }
            not_op {
                say $label $channel "$target is not an operator in $room." 0 warning
            }
            already_op {
                say $label $channel "$target is already an operator in $room." 0 warning
            }
        }
        incr skipped
    }
    say $label $channel "Completed: $queued queued, $skipped skipped."
    audit "$label: Request by $nick ($handle): $queued queued, $skipped skipped."
    return 0
}

# Replace only known GiveOP bindings; leave unrelated scripts alone.
proc ::ffx::channelop::install {} {
    variable settings
    variable active_trigger
    variable active_bindings
    check_settings
    if {[info exists active_bindings]} {
        foreach {trigger callback} $active_bindings {
            catch {unbind pub -|- $trigger $callback}
        }
    }
    if {[info exists active_trigger]} {
        catch {unbind pub -|- $active_trigger ::ffx::channelop::dispatch}
        unset active_trigger
    }
    catch {unbind pub -|- !giveop pub:giveop}
    if {[info exists ::ffx::giveop::bound_command] &&
        [info exists ::ffx::giveop::bound_flag]} {
        catch {unbind pub $::ffx::giveop::bound_flag \
            $::ffx::giveop::bound_command ::ffx::giveop::execute}
    }
    set active_bindings [list \
        [dict get $settings trigger] ::ffx::channelop::dispatch_give \
        [dict get $settings take_trigger] ::ffx::channelop::dispatch_take]
    foreach {trigger callback} $active_bindings {
        bind pub -|- $trigger $callback
    }
    putlog "FFX Projects: GiveOP v2.0.0 Loaded."
    putlog "FFX GiveOP: Control channel: [dict get $settings control_channel]"
    putlog "FFX GiveOP: Commands: [dict get $settings trigger], [dict get $settings take_trigger]"
    putlog "FFX GiveOP: Required flag: +[dict get $settings permission]"
}

::ffx::channelop::install
