# FFX AutoInvite v0.1.0-alpha
# FFX Projects | IRCHistory.eu | FireFoX
# Historical reference: Auto Invite Tcl 1.0 by BLaCkShaDoW.
# Fresh, lightweight implementation of the original concept.
#
# Enable per source channel: .chanset #channel +ffxautoinvite
# Grant local access:         .chattr Handle |+I #channel

namespace eval ::ffxautoinvite {
    variable version "0.1.0-alpha"

    # ---------------- SETTINGS ----------------
    variable destination "#greeceops"
    variable required_flag "I"
    # ------------------------------------------
}

proc ::ffxautoinvite::on_join {nick uhost hand chan} {
    variable destination
    variable required_flag

    # Only explicitly enabled source channels and known users.
    if {[isbotnick $nick] || $hand eq "*"} { return 0 }
    if {![validchan $chan] || ![channel get $chan ffxautoinvite]} { return 0 }

    # The flag must be local to the source channel, not global.
    if {![matchattr $hand "*|+$required_flag" $chan]} { return 0 }

    # Invite from a configured destination where the bot is an operator.
    if {![validchan $destination] || ![botonchan $destination] ||
        ![botisop $destination] || [onchan $nick $destination]} { return 0 }

    # Keep both messages in the regular server queue.
    putserv "INVITE $nick $destination"
    putserv "NOTICE $nick :Invitation requested for $destination."
    return 0
}

proc ::ffxautoinvite::init {} {
    variable version
    variable destination
    variable required_flag

    if {![regexp {^[A-Za-z]$} $required_flag]} {
        error "FFX AutoInvite: required_flag must be a single Eggdrop flag."
    }
    if {$destination eq "" || [regexp {[\x00-\x20\x7f,:]} $destination]} {
        error "FFX AutoInvite: configure a valid single destination channel."
    }

    setudef flag ffxautoinvite
    catch {unbind join - * ::ffxautoinvite::on_join}
    bind join - * ::ffxautoinvite::on_join
    putlog "FFX AutoInvite v$version loaded | destination: $destination | local flag: +$required_flag"
}

::ffxautoinvite::init
