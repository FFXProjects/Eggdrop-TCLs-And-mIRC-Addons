# FFX KeepOut v0.1.0-alpha
# FFX Projects | IRCHistory.eu | FireFoX
# Historical reference: keepout.tcl v1.3 (2000) by slennox.
# Independent implementation of the restricted-channel protection concept.
#
# Enable: .chanset #RestrictedChannel +ffxkeepout
# Allow:  .chattr Handle |+I #RestrictedChannel (or global +I)
# Disable: .chanset #RestrictedChannel -ffxkeepout
# Use one enforcing bot per channel.

namespace eval ::ffxkeepout {
    variable version "0.1.0-alpha"

    # ---------------- SETTINGS ----------------
    variable allowed_flag "I"
    variable ban_minutes 0
    # 0 = kick only; positive value = temporary native channel ban.
    variable ban_type 0
    # Eggdrop maskhost type 0..9; 0 = *!user@host, 2 = *!*@host.
    variable reason "Restricted channel. Access denied."
    variable logging 1
    # ------------------------------------------
}

proc ::ffxkeepout::check_entry {nick uhost hand chan} {
    variable allowed_flag
    variable ban_minutes
    variable ban_type
    variable reason
    variable logging

    if {[isbotnick $nick] || ![validchan $chan]} { return 0 }
    if {![channel get $chan ffxkeepout] ||
        ![botonchan $chan] || ![botisop $chan]} { return 0 }

    # Inspect only the mode letters, never the channel key.
    set modes [lindex [split [getchanmode $chan] " "] 0]
    if {![regexp {^\+[A-Za-z]*[ik][A-Za-z]*$} $modes]} { return 0 }

    # Explicit access via the global OR the local flag.
    if {$hand ne "*" && [matchattr $hand "+${allowed_flag}|+${allowed_flag}" $chan]} {
        return 0
    }

    putserv "KICK $chan $nick :$reason"

    # Zero NEVER reaches newchanban (where it would mean permanent).
    if {$ban_minutes > 0 && [regexp {^[^!@*?[:space:]]+@[^!@*?[:space:]]+$} $uhost]} {
        if {![catch {maskhost "$nick!$uhost" $ban_type} mask] &&
            $mask ne "" && ![isban $mask $chan] && ![ischanban $mask $chan]} {
            if {[catch {newchanban $chan $mask FFX-KeepOut $reason $ban_minutes sticky}]} {
                if {$logging} { putlog "FFX KeepOut: temporary ban could not be added on $chan." }
            }
        }
    }

    if {$logging} { putlog "FFX KeepOut: removal requested for $nick on $chan." }
    return 0
}

proc ::ffxkeepout::init {} {
    variable version
    variable allowed_flag
    variable ban_minutes
    variable ban_type
    variable reason
    variable logging

    if {![regexp {^[A-Za-z]$} $allowed_flag] ||
        ![string is integer -strict $ban_minutes] || $ban_minutes < 0 ||
        ![string is integer -strict $ban_type] || $ban_type < 0 || $ban_type > 9 ||
        $reason eq "" || [regexp {[\x00\r\n]} $reason] ||
        $logging ni {0 1}} {
        error "FFX KeepOut: invalid SETTINGS."
    }

    setudef flag ffxkeepout
    foreach event {join rejn} {
        catch {unbind $event - * ::ffxkeepout::check_entry}
        bind $event - * ::ffxkeepout::check_entry
    }
    putlog "FFX KeepOut v$version loaded | access: +$allowed_flag | ban: ${ban_minutes}m"
}

::ffxkeepout::init
