# ============================================================
# FFX PROJECTS | IRCHISTORY.EU
# FFX Ban System v2.0.0 (release candidate - private testing)
# Global & Channel Ban Management
#
# Revision Coder & Current Maintainer: George (aka FireFoX) - 2026
# Original Creator & Coder: rmm (circa 2002)
# Historical Developers & Contributors: Desolator & immortal
# Project Maintenance: FFX Projects
# Project Website: https://irchistory.eu
# Developer Site: https://ffxprojects.site
# Preserving the past, building the future.
# Where it all begun... IRC is still here.
# Target: Eggdrop 1.10.x / Tcl 8.6+
# Required Global Flag: +M
# Public distribution clearance pending. Private testing only.
# ============================================================

# Keep the existing internal namespace for regression compatibility.
namespace eval ::ffx::globalban {
    # START CONFIGURATION
    variable settings [dict create \
        control_channel {#rmmbotlot} \
        permission M \
        default_duration 1440 \
        channel_default_duration 240 \
        enable_global_bans 1 \
        enable_channel_bans 1 \
        max_duration 43200 \
        whois_timeout 15 \
        protect_bot 1 \
        protect_staff 1 \
        protect_control_members 1 \
        protect_broad_masks 1 \
        protected_masks {} \
        notify_denied 1 \
        logging 1 \
        save_changes 1 \
        sticky_bans 0 \
        list_page_size 8]
    variable commands [dict create \
        {!agban} host_temp {!anban} nick_temp \
        {!pgban} host_perm {!pnban} nick_perm \
        {!aguban} remove {!banreason} reason \
        {!gbanlist} list {!gbansearch} search {!gbanhelp} help \
        {!acban} c_host_temp {!pcban} c_host_perm \
        {!cnban} c_nick_temp {!pcnban} c_nick_perm \
        {!acuban} c_remove {!cbanreason} c_reason \
        {!cbanlist} c_list {!cbansearch} c_search \
        {!cbanhelp} c_help {!banhelp} all_help]
    # END CONFIGURATION
    # Preserve the WHOIS quarantine across rehashes.
    variable pending
    if {![info exists pending]} {set pending {}}
    variable quarantined
    if {![info exists quarantined]} {set quarantined {}}
    variable bound
    if {![info exists bound]} {set bound {}}
}

proc ::ffx::globalban::cfg {key} {
    variable settings
    return [dict get $settings $key]
}
proc ::ffx::globalban::clean {s} {
    regsub -all {[\x00-\x1f\x7f]} $s { } s
    return $s
}
proc ::ffx::globalban::say {target level message {notice 0}} {
    set color [dict get {ok 09 error 04 warn 07 info 10} $level]
    set verb [expr {$notice ? "NOTICE" : "PRIVMSG"}]
    set prefix "\003${color}\002\[BanSystem\]\017 "
    set message [clean $message]
    # Limit by bytes, not just character count, for the IRC line budget.
    while {[string bytelength "$verb $target :$prefix$message"] > 500 && [string length $message]} {
        set message [string range $message 0 end-1]
    }
    puthelp "$verb $target :$prefix$message"
}
proc ::ffx::globalban::audit {message} {
    if {[cfg logging]} {putlog "FFX BanSystem: [clean $message]"}
}
proc ::ffx::globalban::allowed {hand} {
    expr {$hand ne "*" && $hand ne "" && [validuser $hand] && [matchattr $hand [cfg permission]]}
}
proc ::ffx::globalban::nickvalid {n} {
    regexp {^[A-Za-z_\[\]\\\x60\^\{\|\}][A-Za-z0-9_\[\]\\\x60\^\{\|\}\-]{0,62}$} $n
}
proc ::ffx::globalban::maskparts {mask} {
    if {[string bytelength $mask] > 150 || ![regexp {^([^!@]+)!([^!@]+)@([^!@]+)$} $mask -> n u h]} {return {}}
    if {![regexp {^[A-Za-z0-9_\[\]\\\x60\^\{\|\}\-\*\?]+$} $n] ||
        ![regexp {^[A-Za-z0-9~_.?*\-]+$} $u] ||
        ![regexp {^[A-Za-z0-9._:*?\-]+$} $h]} {return {}}
    return [list $n $u $h]
}
proc ::ffx::globalban::validate_mask {mask} {
    set parts [maskparts $mask]
    if {$parts eq {}} {error "Invalid traditional nick!user@host mask (CIDR and extbans are not supported)."}
    lassign $parts n u h
    if {[cfg protect_broad_masks]} {
        # Default: require an exact nick OR an exact, qualified host/IP.
        # Wildcard-only identities, top-level and broad host masks are rejected.
        set exacthost [expr {![regexp {[*?]} $h] && [regexp {[A-Za-z0-9]} $h] && [regexp {[.:]} $h]}]
        if {![nickvalid $n] && !$exacthost} {
            error "Broad ban mask rejected: use an exact nickname or qualified hostname/IP."
        }
    }
    return $mask
}
proc ::ffx::globalban::duration_parse {text {scope ""}} {
    set text [string trim $text]
    set minutes [cfg [expr {$scope eq "" ? "default_duration" : "channel_default_duration"}]]
    if {[regexp {^([0-9]+)([mMhHdD])(?:\s+|$)(.*)$} $text -> amount unit rest]} {
        if {[string length $amount] > 6} {error "Duration is too large."}
        scan $amount %d amount
        set minutes [expr {$amount * [dict get {m 1 h 60 d 1440} [string tolower $unit]]}]
        set text [string trim $rest]
    }
    if {$minutes < 1 || $minutes > [cfg max_duration]} {error "Duration outside allowed range (1-[cfg max_duration] minutes)."}
    return [list $minutes $text]
}
proc ::ffx::globalban::reason_valid {reason} {
    set reason [string trim $reason]
    if {$reason eq "" || [regexp {[\x00-\x1f\x7f]} $reason] || [string bytelength $reason] > 120 || [string index $reason 0] eq "@"} {
        error "Reason required (1-120 bytes, no control characters or leading @)."
    }
    return $reason
}
# Conservative intersection of two IRC wildcard patterns (* and ?).
# Each position pair is visited at most once. Component boundaries are fixed.
proc ::ffx::globalban::overlap {a b} {
    set na [string length $a]; set nb [string length $b]
    set todo {{0 0}}; set seen {}
    for {set k 0} {$k < [llength $todo]} {incr k} {
        set pair [lindex $todo $k]
        if {[dict exists $seen $pair]} {continue}
        dict set seen $pair 1
        lassign $pair i j
        if {$i == $na && $j == $nb} {return 1}
        set x [string index $a $i]; set y [string index $b $j]
        if {$x eq "*"} {lappend todo [list [expr {$i+1}] $j]}
        if {$y eq "*"} {lappend todo [list $i [expr {$j+1}]]}
        if {$i == $na || $j == $nb} {continue}
        if {$x eq "*" || $y eq "*" || $x eq "?" || $y eq "?" || [rfcequal $x $y]} {
            set ni [expr {$i + ($x ne "*")}]
            set nj [expr {$j + ($y ne "*")}]
            if {$ni != $i || $nj != $j} {lappend todo [list $ni $nj]}
        }
    }
    return 0
}
proc ::ffx::globalban::masks_overlap {a b} {
    set aa [maskparts $a]; set bb [maskparts $b]
    # Unknown stored mask syntax cannot be safely evaluated: fail closed.
    if {$aa eq {} || $bb eq {}} {return 1}
    foreach x $aa y $bb {if {![overlap $x $y]} {return 0}}
    return 1
}
proc ::ffx::globalban::staff {hand {chan ""}} {
    if {$hand eq "" || $hand eq "*" || ![validuser $hand]} {return 0}
    foreach flag {M N n m o b f} {if {[matchattr $hand $flag]} {return 1}}
    if {$chan ne ""} {
        foreach flag {n m o f} {if {[matchattr $hand "-|$flag" $chan]} {return 1}}
    }
    return 0
}
proc ::ffx::globalban::protected_check {mask} {
    if {[cfg protect_bot]} {
        if {![info exists ::botname] || [maskparts $::botname] eq {}} {error "Bot identity is not available; ban refused."}
        if {[matchaddr $mask $::botname]} {error "Mask matches the bot itself."}
    }
    foreach p [cfg protected_masks] {
        if {[masks_overlap $mask $p]} {error "Mask overlaps a configured protected identity."}
    }
    if {[cfg protect_staff]} {
        foreach h [userlist] {
            set protected [staff $h]
            if {!$protected} {
                foreach c [channels] {if {[staff $h $c]} {set protected 1; break}}
            }
            if {!$protected} {continue}
            foreach p [getuser $h HOSTS] {
                # Eggdrop partyline-only Telnet identities cannot match IRC users.
                if {[string match -nocase {-telnet!*} $p]} {continue}
                # A nick-only ban cannot be correlated with an offline account
                # whose host record does not constrain the nickname. Otherwise
                # virtually every nickname ban would overlap every staff host.
                lassign [maskparts $mask] mn mu mh
                lassign [maskparts $p] pn pu ph
                if {$mu eq "*" && $mh eq "*" && $pn eq "*"} {continue}
                if {[masks_overlap $mask $p]} {error "Mask may affect a protected staff account."}
            }
        }
    }
    foreach c [channels] {
        if {![botonchan $c]} {continue}
        foreach n [chanlist $c] {
            set uh [getchanhost $n $c]
            set address "$n!$uh"
            if {$uh eq ""} {continue}
            if {![matchaddr $mask $address]} {continue}
            if {([cfg protect_bot] && [isbotnick $n]) ||
                ([cfg protect_control_members] && [rfcequal $c [cfg control_channel]]) ||
                ([cfg protect_staff] && [staff [nick2hand $n $c] $c])} {
                error "Mask matches a protected online user."
            }
        }
    }
}
proc ::ffx::globalban::scope_entries {scope} {
    if {$scope eq ""} {return [banlist]}
    return [banlist $scope]
}
proc ::ffx::globalban::channel_scope {name} {
    foreach c [channels] {
        if {[rfcequal $c $name] && [validchan $c]} {return $c}
    }
    error "Unknown or unmanaged channel: $name."
}
proc ::ffx::globalban::scope_enabled {scope} {
    if {$scope eq ""} {
        if {![cfg enable_global_bans]} {error "Global ban commands are disabled."}
    } else {
        if {![cfg enable_channel_bans]} {error "Channel ban commands are disabled."}
        channel_scope $scope
    }
}
proc ::ffx::globalban::exact_entry {mask {scope ""}} {
    foreach entry [scope_entries $scope] {if {[rfcequal [lindex $entry 0] $mask]} {return $entry}}
    return {}
}
proc ::ffx::globalban::persist {chan} {
    if {[cfg save_changes] && [catch {save} problem]} {
        audit "Save failed: $problem"
        say $chan warn "In-memory change made; saving failed. Check partyline."
    }
}
proc ::ffx::globalban::apply_ban {chan hand mask minutes reason {scope ""}} {
    scope_enabled $scope
    if {$scope ne ""} {
        channel_scope $scope
        if {![botonchan $scope] || ![botisop $scope]} {error "Bot must be on $scope with operator status."}
    }
    validate_mask $mask
    protected_check $mask
    set option [expr {[cfg sticky_bans] ? "sticky" : "none"}]
    set life [expr {$minutes == 0 ? "Permanent" : "$minutes minutes"}]
    if {$scope eq ""} {
        if {[exact_entry $mask] ne {}} {error "That exact global ban already exists."}
        # Eggdrop 1.10.2 killban queues -b on ALL configured channels.
        foreach c [channels] {
            if {[isban $mask $c -channel]} {error "Same mask already exists in a channel banlist; resolve that first."}
        }
        newban $mask $hand $reason $minutes $option
        set label "Global ban stored: $mask"
    } else {
        # Avoid identical cross-scope masks, including expiry side effects.
        if {[exact_entry $mask] ne {}} {error "Same mask already exists in the global banlist."}
        if {[exact_entry $mask $scope] ne {}} {error "That exact channel ban already exists."}
        newchanban $scope $mask $hand $reason $minutes $option
        set label "Channel ban stored: $mask on $scope"
    }
    if {[exact_entry $mask $scope] eq {}} {error "Eggdrop did not store the requested mask. Check partyline."}
    audit "ADD handle=$hand scope=$scope mask=$mask minutes=$minutes reason=$reason"
    say $chan ok "$label | $life | By: $hand | Reason: $reason"
    if {$scope eq ""} {
        set ready 0; set other 0
        foreach c [channels] {
            if {[botonchan $c] && [botisop $c]} {incr ready} else {incr other}
        }
        audit "Channels with bot op: $ready; others: $other. Native enforcement requested; server modes not confirmed."
    } else {
        audit "Channel $scope: Native enforcement requested; server modes not confirmed."
    }
    persist $chan
}
proc ::ffx::globalban::remove_ban {chan hand mask} {
    set entry [exact_entry $mask]
    if {$entry eq {}} {error "Exact global mask not found. Use !gbansearch first."}
    set mask [lindex $entry 0]
    foreach c [channels] {
        if {[isban $mask $c -channel]} {error "Removal refused: same mask exists in a channel-specific banlist."}
    }
    if {![killban $mask] || [exact_entry $mask] ne {}} {error "Eggdrop did not remove the requested ban."}
    audit "REMOVE handle=$hand mask=$mask"
    say $chan ok "Global ban removed: $mask."
    audit "Native mode removal requested; server modes not confirmed."
    persist $chan
}
proc ::ffx::globalban::remove_channel_ban {chan hand scope mask} {
    scope_enabled $scope
    if {![botonchan $scope] || ![botisop $scope]} {error "Bot must be on $scope with operator status."}
    if {[maskparts $mask] eq {}} {error "Specify one exact traditional nick!user@host mask."}
    if {[exact_entry $mask] ne {}} {error "Removal refused: same mask exists in the global banlist."}
    set entry [exact_entry $mask $scope]
    if {$entry ne {}} {
        set mask [lindex $entry 0]
        if {![killchanban $scope $mask] || [exact_entry $mask $scope] ne {}} {error "Eggdrop did not remove the requested channel ban."}
        audit "REMOVE handle=$hand scope=$scope mask=$mask; native mode removal requested."
        say $chan ok "Channel ban removed: $mask on $scope."
        persist $chan
        return
    }
    # Only an exact observed server-side mask; never expand wildcards into a list.
    foreach entry [chanbans $scope] {
        if {![rfcequal [lindex $entry 0] $mask]} {continue}
        set mask [lindex $entry 0]
        pushmode $scope -b $mask
        audit "MANUAL REMOVE handle=$hand scope=$scope mask=$mask; mode queued, not confirmed."
        say $chan ok "Channel unban queued: $mask on $scope."
        return
    }
    error "Exact channel ban not found on $scope."
}
# One active WHOIS, with per-target quarantine for abandoned requests.
# Never expire quarantine by time alone: a late reply could match a new request.
# A matching terminal 318 or server reconnect releases the target.
# Cap abandoned requests to bound memory without dropping stale-reply protection.
proc ::ffx::globalban::quarantine_index {target} {
    variable quarantined
    for {set i 0} {$i < [llength $quarantined]} {incr i} {
        if {[rfcequal $target [lindex $quarantined $i]]} {return $i}
    }
    return -1
}
proc ::ffx::globalban::cancel_timer {} {
    variable pending
    if {[dict exists $pending timer]} {catch {killutimer [dict get $pending timer]}; dict unset pending timer}
}
proc ::ffx::globalban::abandon_whois {} {
    variable pending; variable quarantined
    if {$pending eq {}} {return}
    cancel_timer
    set target [dict get $pending target]
    if {[quarantine_index $target] < 0} {lappend quarantined $target}
    set pending {}
}
proc ::ffx::globalban::whois_timeout {} {
    variable pending
    if {$pending eq {} || [dict get $pending state] ne "active"} {return}
    dict unset pending timer
    set chan [dict get $pending chan]; set target [dict get $pending target]
    abandon_whois
    say $chan error "WHOIS timed out for $target; no ban added."
    audit "WHOIS timeout target=$target; target quarantined until terminal reply or reconnect."
}
proc ::ffx::globalban::start_whois {nick uh hand chan target minutes reason {scope ""}} {
    variable pending; variable quarantined
    if {$pending ne {}} {error "A WHOIS request is pending. Try again shortly."}
    if {[quarantine_index $target] >= 0} {error "WHOIS target is quarantined. Wait for its terminal reply or reconnect the bot."}
    if {[llength $quarantined] >= 64} {error "WHOIS quarantine limit reached. Reconnect the bot before retrying."}
    if {[isbotnick $target]} {error "Cannot ban the bot."}
    set pending [dict create state active nick $nick uh $uh hand $hand chan $chan target $target minutes $minutes reason $reason scope $scope result {}]
    if {[catch {
        dict set pending timer [utimer [cfg whois_timeout] ::ffx::globalban::whois_timeout]
        putserv "WHOIS $target $target"
    } problem]} {
        abandon_whois
        error "Could not queue WHOIS safely."
    }
    audit "Resolving hostname for $target (requested by $hand)."
}
proc ::ffx::globalban::raw_whois {from numeric text} {
    variable pending; variable quarantined
    set words [regexp -all -inline {\S+} $text]
    if {[llength $words] < 2 || ![isbotnick [lindex $words 0]]} {return 0}
    set target [lindex $words 1]
    set qi [quarantine_index $target]
    if {$qi >= 0} {
        if {$numeric eq "318"} {
            set quarantined [lreplace $quarantined $qi $qi]
            audit "WHOIS quarantine released for $target."
        }
        return 0
    }
    if {$pending eq {} || ![rfcequal $target [dict get $pending target]]} {return 0}
    if {$numeric eq "401"} {
        set chan [dict get $pending chan]
        abandon_whois
        say $chan error "WHOIS target not found; no ban added."
        return 0
    }
    if {$numeric eq "311"} {
        if {[llength $words] < 5 || [dict get $pending result] ne {}} {
            set chan [dict get $pending chan]
            abandon_whois
            say $chan error "Ambiguous WHOIS response; no ban added."
        } else {
            dict set pending result [list [lindex $words 1] [lindex $words 2] [lindex $words 3]]
        }
        return 0
    }
    if {$numeric ne "318"} {return 0}
    cancel_timer
    set request $pending; set pending {}
    if {[dict get $request state] ne "active"} {return 0}
    set chan [dict get $request chan]; set nick [dict get $request nick]; set hand [dict get $request hand]
    if {![rfcequal $chan [cfg control_channel]] || ![validchan $chan] || ![botonchan $chan] ||
        ![onchan $nick $chan] || ![allowed $hand] || ![rfcequal [nick2hand $nick $chan] $hand] ||
        ![rfcequal [getchanhost $nick $chan] [dict get $request uh]]} {
        audit "WHOIS cancelled: requester identity or permission changed"
        return 0
    }
    if {[catch {
        if {[dict get $request result] eq {}} {error "WHOIS returned no hostname; no ban added."}
        lassign [dict get $request result] target ident host
        if {![nickvalid $target] || [regexp {[*?]} "$ident$host"] || [maskparts "$target!$ident@$host"] eq {}} {error "Invalid WHOIS identity."}
        if {[cfg protect_staff] && [staff [finduser "$target!$ident@$host"]]} {error "WHOIS target is protected staff."}
        apply_ban $chan $hand "*!*@$host" [dict get $request minutes] [dict get $request reason] [dict get $request scope]
    } problem]} {say $chan error $problem; audit "WHOIS ADD refused: $problem"}
    return 0
}
proc ::ffx::globalban::event {type args} {
    variable pending; variable quarantined
    if {$type in {disconnect-server init-server}} {
        cancel_timer
        set pending {}; set quarantined {}
    } else {
        # Also migrates a pending discard state from the previous release.
        abandon_whois
    }
    return 0
}
proc ::ffx::globalban::entry_text {entry} {
    lassign $entry mask comment expires added last creator
    if {$expires == 0} {
        set life "Duration: Permanent"
    } else {
        set life "Remaining: [duration [expr {max(0,$expires-[unixtime])}]]"
    }
    return "$mask | $life | By: $creator | Reason: $comment"
}
proc ::ffx::globalban::show_list {chan pattern page {search 0} {scope ""}} {
    if {![regexp {^[1-9][0-9]{0,5}$} $page]} {error "Page must be a positive number."}
    set matches {}
    foreach e [scope_entries $scope] {
        if {!$search || [matchstr $pattern [lindex $e 0]]} {lappend matches $e}
    }
    set size [cfg list_page_size]; set total [llength $matches]
    if {!$total} {
        if {$scope eq ""} {
            if {$search} {say $chan info "No matching global bans."} else {say $chan info "The global ban list is currently empty."}
        } else {
            if {$search} {say $chan info "No matching channel bans on $scope."} else {say $chan info "The channel ban list for $scope is currently empty."}
        }
        return
    }
    set pages [expr {($total+$size-1)/$size}]
    if {$page > $pages} {error "Page out of range (1-$pages)."}
    set start [expr {($page-1)*$size}]
    if {$scope eq ""} {say $chan info "Global bans: $total | Page $page/$pages"} else {say $chan info "Channel bans on $scope: $total | Page $page/$pages"}
    foreach e [lrange $matches $start [expr {$start+$size-1}]] {say $chan info [entry_text $e]}
}
proc ::ffx::globalban::dispatch {action nick uh hand chan text} {
    if {![rfcequal $chan [cfg control_channel]]} {return 0}
    if {![allowed $hand]} {
        if {[cfg notify_denied]} {say $nick error "Access denied. You do not have permission to use this command." 1}
        audit "DENIED nick=$nick action=$action"
        return 0
    }
    if {[catch {execute $action $nick $uh $hand $chan [string trim $text]} problem]} {
        say $chan error $problem
        audit "REFUSED handle=$hand action=$action reason=$problem"
    }
    return 0
}
proc ::ffx::globalban::execute {action nick uh hand chan text} {
    set scope ""
    if {$action eq "all_help"} {
        if {$text ne ""} {error "Usage: !banhelp"}
        if {[cfg enable_global_bans]} {execute help $nick $uh $hand $chan ""}
        if {[cfg enable_channel_bans]} {execute c_help $nick $uh $hand $chan ""}
        return
    }
    if {$action eq "c_help"} {
        if {![cfg enable_channel_bans]} {error "Channel ban commands are disabled."}
        if {$text ne ""} {error "Usage: !cbanhelp"}
        say $chan info "!acban #channel target ?duration? reason | !cnban #channel nick ?duration? reason"
        say $chan info "!pcban #channel target reason | !pcnban #channel nick reason | !acuban #channel exact-mask"
        say $chan info "!cbanlist #channel ?page? | !cbansearch #channel pattern ?page? | !cbanreason #channel exact-mask"
        say $chan info "Default channel duration: [cfg channel_default_duration] minutes. Lists show stored channel bans, not global or manual modes."
        return
    }
    if {[string match c_* $action]} {
        if {![regexp {^(\S+)(?:\s+(.*))?$} $text -> name rest]} {error "Specify a managed channel. Use !cbanhelp."}
        set scope [channel_scope $name]
        set text [string trim $rest]
        set action [string range $action 2 end]
    }
    scope_enabled $scope
    set words [regexp -all -inline {\S+} $text]
    switch -- $action {
        help {
            if {$text ne ""} {error "Usage: !gbanhelp"}
            say $chan info "!agban target ?duration? reason | !anban nick ?duration? reason | !pgban target reason | !pnban nick reason"
            say $chan info "!aguban exact-mask | !banreason exact-mask | !gbanlist ?page? | !gbansearch pattern ?page?"
            say $chan info "Durations: 30m, 6h, 7d. Default: [cfg default_duration] minutes. Use host:hostname to force host interpretation."
        }
        list {
            if {[llength $words] > 1} {error "Usage: !gbanlist ?page? or !cbanlist #channel ?page?"}
            show_list $chan * [expr {$text eq "" ? 1 : $text}] 0 $scope
        }
        search {
            if {[llength $words] < 1 || [llength $words] > 2 || [string bytelength [lindex $words 0]] > 150} {error "Usage: !gbansearch pattern ?page? or !cbansearch #channel pattern ?page?"}
            show_list $chan [lindex $words 0] [expr {[llength $words] == 2 ? [lindex $words 1] : 1}] 1 $scope
        }
        reason - remove {
            if {[llength $words] != 1} {error "Specify one exact mask; use the corresponding search command for wildcard searches."}
            set mask [lindex $words 0]
            if {$action eq "remove"} {
                if {$scope eq ""} {remove_ban $chan $hand $mask} else {remove_channel_ban $chan $hand $scope $mask}
            } else {
                set e [exact_entry $mask $scope]
                if {$e eq {}} {error "Exact ban not found in the selected banlist."}
                say $chan info [entry_text $e]
            }
        }
        host_temp - host_perm - nick_temp - nick_perm {
            if {$scope ne "" && (![botonchan $scope] || ![botisop $scope])} {error "Bot must be on $scope with operator status."}
            if {![regexp {^(\S+)\s+(.+)$} $text -> target reason]} {error "Target and reason required. Use !banhelp."}
            if {[string bytelength $target] > 150} {error "Target is too long."}
            if {[string match *_perm $action]} {set minutes 0} else {lassign [duration_parse $reason $scope] minutes reason}
            set reason [reason_valid $reason]
            if {[string match nick_* $action]} {
                if {![nickvalid $target]} {error "Specify one exact IRC nickname."}
                apply_ban $chan $hand "$target!*@*" $minutes $reason $scope
            } elseif {[regexp -nocase {^host:(.+)$} $target -> host]} {
                apply_ban $chan $hand "*!*@$host" $minutes $reason $scope
            } elseif {[string first ! $target] >= 0} {
                apply_ban $chan $hand $target $minutes $reason $scope
            } elseif {[string first @ $target] >= 0} {
                apply_ban $chan $hand "*!$target" $minutes $reason $scope
            } elseif {[regexp {[.:]} $target]} {
                apply_ban $chan $hand "*!*@$target" $minutes $reason $scope
            } elseif {[nickvalid $target]} {
                start_whois $nick $uh $hand $chan $target $minutes $reason $scope
            } else {error "Invalid target; specify nickname, hostname or traditional hostmask."}
        }
        default {error "Unknown command."}
    }
}
proc ::ffx::globalban::install {} {
    variable commands; variable bound
    # Remove our previous handlers, including changed triggers, on rehash.
    foreach b $bound {catch {unbind {*}$b}}
    set bound {}
    event prerehash
    # Remove known original GlobalBan and ChannelBan bindings only.
    foreach {trigger handler} {
        !agban intern:globalban_add !anban intern:globalban_add_nban
        !aguban intern:globalban_del !banreason intern:globalban_givereason
        !pnban intern:globalban_add_pban
        !acban pub:chban !unban pub:acuban !acuban pub:acuban
    } {catch {unbind pub -|- $trigger $handler}}
    foreach {numeric handler} {311 intern:WhoisForGlobalBan 318 intern:WhoisForGlobalBan_End 401 intern:WhoisForGlobalBan_Error} {
        catch {unbind raw -|- $numeric $handler}
    }
    if {[cfg permission] ni {M N} || ![regexp {^#[^ ,:\x00-\x20]+$} [cfg control_channel]]} {error "FFX BanSystem: invalid permission or control channel"}
    foreach key {protect_bot protect_staff protect_control_members protect_broad_masks notify_denied logging save_changes sticky_bans enable_global_bans enable_channel_bans} {
        if {[cfg $key] ni {0 1}} {error "FFX BanSystem: invalid boolean $key"}
    }
    foreach {key min max} {default_duration 1 43200 channel_default_duration 1 43200 max_duration 1 525600 whois_timeout 5 120 list_page_size 1 10} {
        set value [cfg $key]
        if {![string is integer -strict $value] || $value < $min || $value > $max} {error "FFX BanSystem: invalid $key"}
    }
    if {[cfg default_duration] > [cfg max_duration] || [cfg channel_default_duration] > [cfg max_duration]} {error "FFX BanSystem: invalid duration range"}
    foreach p [cfg protected_masks] {if {[maskparts $p] eq {}} {error "FFX BanSystem: invalid protected mask"}}
    dict for {trigger action} $commands {
        set handler ::ffx::globalban::pub_$action
        proc $handler {nick uh hand chan text} [format {return [::ffx::globalban::dispatch %s $nick $uh $hand $chan $text]} [list $action]]
        lappend bound [list pub -|- $trigger $handler]
    }
    foreach n {311 318 401} {lappend bound [list raw -|- $n ::ffx::globalban::raw_whois]}
    foreach e {prerehash disconnect-server init-server} {lappend bound [list evnt - $e ::ffx::globalban::event]}
    foreach b $bound {bind {*}$b}
    putlog "FFX Ban System v2.0.0 loaded (global +[cfg permission], [cfg control_channel])."
}
::ffx::globalban::install
