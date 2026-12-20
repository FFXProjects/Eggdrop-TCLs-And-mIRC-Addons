# FFX AKA System v0.1.0-alpha
# FFX Projects | IRCHistory.eu | FireFoX
# Original lightweight Eggdrop Tcl implementation.
# Requires Eggdrop 1.10.x, Tcl 8.6+, server/irc/channels modules.
# +ffxaka monitors presence; +ffxakaquery permits authorized !aka queries.
# Both flags are OFF by default. No historical import.
# Initial scan runs at the next periodic tick (within 5 minutes); JOIN/NICK
# observations work immediately. No native scan in got-chanlist.

namespace eval ::ffxaka {
    # -------------------------- SETTINGS --------------------------
    variable version "0.1.0-alpha"
    variable access_flag M
    variable retention_days 60
    variable interval 300
    variable max_aliases 20
    variable max_identities 10000
    variable max_results 3
    # Leave blank to use IRC NETWORK (or Eggdrop's configured network).
    # If necessary, specify a unique, stable network label per bot.
    variable network_id ""
    # Leave blank to use the configured botnet-nick (or configured nick).
    variable database_id ""
    variable data_dir [file join [pwd] ffxaka-data]
    # --------------------------------------------------------------
    foreach {name value} {
        records {} dirty 0 active {} dbfile {} mapping rfc1459
        blocked 0 capacity_warned 0 scope_warned 0
    } {
        if {![info exists $name]} { variable $name $value }
    }
}

proc ::ffxaka::log {message} { putlog "FFX AKA: $message" }

proc ::ffxaka::enabled {chan flag} {
    if {![validchan $chan]} { return 0 }
    if {[catch {channel get $chan $flag} value]} { return 0 }
    return [expr {$value == 1}]
}

proc ::ffxaka::ascii_lower {value} {
    return [string map {A a B b C c D d E e F f G g H h I i J j K k L l M m N n O o P p Q q R r S s T t U u V v W w X x Y y Z z} $value]
}

proc ::ffxaka::fold {nick} {
    variable mapping
    set nick [ascii_lower $nick]
    if {$mapping eq "ascii"} { return $nick }
    set pairs [list [format %c 91] [format %c 123] [format %c 93] [format %c 125] [format %c 92] |]
    if {$mapping eq "rfc1459"} { lappend pairs ^ ~ }
    return [string map $pairs $nick]
}

proc ::ffxaka::valid_nick {nick} {
    return [expr {$nick ne "" && [string bytelength $nick] <= 64 &&
        ![regexp {[\x00-\x20\x7f-\x9f!,@:*?]} $nick]}]
}

proc ::ffxaka::network_scope {} {
    variable network_id
    variable database_id
    set net [string trim $network_id]
    if {$net eq ""} {
        if {[catch {isupport get NETWORK} net]} { set net "" }
        if {$net eq "" && [info exists ::network]} { set net [set ::network] }
    }
    set bot [string trim $database_id]
    if {$bot eq "" && [info exists ::botnet-nick]} { set bot [set ::botnet-nick] }
    if {$bot eq "" && [info exists ::nick]} { set bot [set ::nick] }
    set net [ascii_lower [string trim $net]]
    set bot [ascii_lower [string trim $bot]]
    if {$net eq "" || $bot eq "" || [string bytelength $net] > 64 ||
        [string bytelength $bot] > 48 || [regexp {[\x00-\x20\x7f]} "$net$bot"]} {
        return {}
    }
    return [list $bot $net]
}

proc ::ffxaka::load_db {} {
    variable records
    variable active
    variable dbfile
    variable mapping
    variable max_identities
    variable max_aliases
    set records {}
    if {![file exists $dbfile]} { return }
    if {[file size $dbfile] > 33554432} { error "database too large" }
    if {$::tcl_platform(platform) eq "unix"} {
        file attributes $dbfile -permissions 0600
    }
    set fd [open $dbfile r]
    try {
        fconfigure $fd -encoding utf-8 -translation lf
        set raw [read $fd]
    } finally { close $fd }
    if {[llength $raw] != 5} { error "invalid format" }
    lassign $raw magic schema scope savedmap data
    if {$magic ne "FFXAKA" || $schema ne "1" || $scope ne $active || $savedmap ne $mapping} {
        error "database scope or format mismatch"
    }
    if {[dict size $data] > $max_identities} { error "record limit exceeded" }
    dict for {key record} $data {
        if {[llength $key] != 2 || [lindex $key 0] ni {host account} ||
            [string bytelength [lindex $key 1]] > 512} { error "invalid identity" }
        set last [dict get $record last]
        set aliases [dict get $record aliases]
        if {![string is wideinteger -strict $last] || $last < 0 ||
            [dict size $aliases] == 0 || [dict size $aliases] > $max_aliases} { error "invalid record" }
        dict for {name nick} $aliases {
            if {![valid_nick $nick] || [fold $nick] ne $name} { error "invalid nickname" }
        }
    }
    set records $data
}

proc ::ffxaka::ready {} {
    variable active
    variable blocked
    variable mapping
    variable dbfile
    variable data_dir
    variable dirty
    variable scope_warned
    if {$blocked} { return 0 }
    if {$active ne ""} { return 1 }
    set scope [network_scope]
    if {$scope eq ""} {
        if {!$scope_warned} {
            log "Network/bot identity unavailable; tracking waits. Set network_id/database_id if needed."
            set scope_warned 1
        }
        return 0
    }
    set mapping rfc1459
    if {![catch {isupport get CASEMAPPING} value] && $value in {ascii strict-rfc1459 rfc1459}} {
        set mapping $value
    }
    set active $scope
    # Encode the two components separately to avoid oversized filenames.
    set bot [binary encode hex [encoding convertto utf-8 [lindex $scope 0]]]
    set net [binary encode hex [encoding convertto utf-8 [lindex $scope 1]]]
    set dbfile [file join $data_dir "${bot}-${net}.db"]
    if {[catch {
        file mkdir $data_dir
        if {$::tcl_platform(platform) eq "unix"} {
            file attributes $data_dir -permissions 0700
        }
        load_db
    }]} {
        set blocked 1
        log "Database unavailable or invalid; tracking disabled for this connection. Existing data not overwritten."
        return 0
    }
    set dirty 0
    set scope_warned 0
    prune
    return 1
}

proc ::ffxaka::flush {} {
    variable active
    variable blocked
    variable dirty
    variable records
    variable mapping
    variable dbfile
    if {!$dirty || $blocked || $active eq ""} { return 1 }
    set tmp "${dbfile}.[pid].[clock clicks].tmp"
    if {[catch {
        set fd [open $tmp {WRONLY CREAT EXCL} 0600]
        try {
            fconfigure $fd -encoding utf-8 -translation lf
            puts $fd [list FFXAKA 1 $active $mapping $records]
        } finally { close $fd }
        file rename -force -- $tmp $dbfile
    }]} {
        catch {file delete -- $tmp}
        log "Database write failed; unsaved changes retained in memory."
        return 0
    }
    set dirty 0
    return 1
}

proc ::ffxaka::prune {{now ""}} {
    variable records
    variable dirty
    variable retention_days
    variable capacity_warned
    if {$now eq ""} { set now [clock seconds] }
    set cutoff [expr {$now - $retention_days * 86400}]
    dict for {key record} $records {
        if {[dict get $record last] <= $cutoff} {
            dict unset records $key
            set dirty 1
            set capacity_warned 0
        }
    }
}

proc ::ffxaka::account_ok {} {
    # Eggdrop 1.10.2's accounttracking can dereference a missing capability.
    # Do NOT call it, even inside catch: a native crash cannot be caught by Tcl.
    # Check negotiated capabilities and WHOX support independently.
    if {[catch {cap enabled} enabled_caps]} { return 0 }
    if {[catch {
        set have_caps [expr {
            [lsearch -exact $enabled_caps extended-join] >= 0 &&
            [lsearch -exact $enabled_caps account-notify] >= 0
        }]
    }] || !$have_caps} { return 0 }
    if {[catch {isupport isset WHOX} whox] || $whox ne "1"} { return 0 }
    # Account status must be refreshed by Eggdrop's WHOX implementation.
    if {![info exists ::use-354] || [set ::use-354] ne "1"} { return 0 }
    return 1
}

proc ::ffxaka::identity {nick uhost chan {account ""}} {
    if {[account_ok]} {
        if {$account eq ""} { catch {set account [getaccount $nick $chan]} }
        if {$account ne "" && $account ne "*" && [string bytelength $account] <= 128 &&
            ![regexp {[\x00-\x20\x7f]} $account]} {
            return [list account [ascii_lower $account]]
        }
    }
    # Keep ident exact, including ~; compare only the host case-insensitively.
    if {[string bytelength $uhost] <= 512 &&
        [regexp {^([^!@[:space:]]+)@([^!@[:space:]]+)$} $uhost -> ident host] &&
        ![regexp {[\x00-\x20\x7f]} $uhost]} {
        return [list host "$ident@[ascii_lower $host]"]
    }
    return {}
}

proc ::ffxaka::remember {key nick {now ""}} {
    variable records
    variable dirty
    variable max_aliases
    variable max_identities
    variable retention_days
    variable capacity_warned
    if {$key eq "" || ![valid_nick $nick]} { return }
    if {$now eq ""} { set now [clock seconds] }
    if {[dict exists $records $key] &&
        [dict get $records $key last] <= $now - $retention_days * 86400} {
        dict unset records $key
        set dirty 1
    }
    if {![dict exists $records $key]} {
        if {[dict size $records] >= $max_identities} {
            if {!$capacity_warned} {
                log "Identity capacity reached; new identities skipped until space becomes available."
                set capacity_warned 1
            }
            return
        }
        set record [dict create last $now aliases {}]
    } else {
        set record [dict get $records $key]
    }
    set aliases [dict get $record aliases]
    set name [fold $nick]
    # Preserve recency order; remove/reinsert, then trim the oldest aliases.
    dict unset aliases $name
    dict set aliases $name $nick
    while {[dict size $aliases] > $max_aliases} {
        dict unset aliases [lindex [dict keys $aliases] 0]
    }
    dict set record aliases $aliases
    dict set record last $now
    if {![dict exists $records $key] || [dict get $records $key] ne $record} {
        dict set records $key $record
        set dirty 1
    }
}

proc ::ffxaka::observe {nick uhost chan {account ""}} {
    if {[isbotnick $nick] || ![enabled $chan ffxaka] || ![ready]} { return }
    remember [identity $nick $uhost $chan $account] $nick
}

proc ::ffxaka::join {nick uhost hand chan} {
    observe $nick $uhost $chan
    return 0
}

proc ::ffxaka::leave {nick uhost hand chan args} {
    observe $nick $uhost $chan
    return 0
}

proc ::ffxaka::nickchange {nick uhost hand chan newnick} {
    if {[isbotnick $newnick] || ![enabled $chan ffxaka] || ![ready]} { return 0 }
    # A NICK event directly links the old and new nick under the same evidence.
    set account ""
    if {[account_ok]} {
        catch {set account [getaccount $newnick $chan]}
        if {$account eq ""} { catch {set account [getaccount $nick $chan]} }
    }
    set key [identity $newnick $uhost $chan $account]
    remember $key $nick
    remember $key $newnick
    return 0
}

proc ::ffxaka::accountchange {nick uhost hand chan account} {
    if {[account_ok]} { observe $nick $uhost $chan $account }
    return 0
}

proc ::ffxaka::scan {chan} {
    if {![enabled $chan ffxaka] || ![botonchan $chan] || ![ready]} { return }
    foreach nick [chanlist $chan] {
        if {[isbotnick $nick] || [onchansplit $nick $chan]} { continue }
        if {[catch {getchanhost $nick $chan} uhost]} { continue }
        remember [identity $nick $uhost $chan] $nick
    }
}

proc ::ffxaka::tick {} {
    foreach chan [channels] { scan $chan }
    variable active
    variable blocked
    if {$active ne "" && !$blocked} {
        prune
        flush
    }
}

proc ::ffxaka::disconnected {args} {
    variable active
    variable blocked
    variable records
    variable dirty
    variable scope_warned
    variable capacity_warned
    if {![flush]} {
        # Do not let a failed save mix old-network data into a new connection.
        log "Unsaved records discarded on disconnect to preserve network isolation."
    }
    set active {}
    set records {}
    set dirty 0
    set blocked 0
    set scope_warned 0
    set capacity_warned 0
}

proc ::ffxaka::notice {nick message} {
    puthelp "NOTICE $nick :\[FFX AKA\] $message"
}

proc ::ffxaka::query {nick uhost hand chan arguments} {
    variable records
    variable access_flag
    variable max_results
    variable retention_days
    if {![enabled $chan ffxakaquery] || $hand eq "*" || ![matchattr $hand $access_flag]} { return 0 }
    set requested [string trim $arguments]
    if {![valid_nick $requested]} {
        notice $nick "Usage: !aka nickname (exact nickname only)."
        return 0
    }
    if {![ready]} {
        notice $nick "Database unavailable. Please try again later."
        return 0
    }
    prune
    set name [fold $requested]
    set matches 0
    dict for {key record} $records {
        set aliases [dict get $record aliases]
        if {![dict exists $aliases $name]} { continue }
        incr matches
        if {$matches > $max_results} { continue }
        set label "possible user@host match"
        if {[lindex $key 0] eq "account"} { set label "account match" }
        dict unset aliases $name
        if {[dict size $aliases] == 0} {
            notice $nick "$requested ($label): no other observed nicknames."
            continue
        }
        set prefix "$requested ($label): "
        set line $prefix
        foreach alias [dict values $aliases] {
            set sep [expr {$line eq $prefix ? "" : ", "}]
            if {[string bytelength "$line$sep$alias"] > 350} {
                notice $nick $line
                set line "$prefix$alias"
            } else {
                append line $sep $alias
            }
        }
        if {$line ne $prefix} { notice $nick $line }
    }
    if {$matches == 0} {
        notice $nick "No records found for $requested. Previous records may have expired after $retention_days days of no observed presence in any monitored channel."
    } elseif {$matches > 1} {
        notice $nick "Multiple independent matches ($matches); these records are not linked to each other."
        if {$matches > $max_results} { notice $nick "Showing the first $max_results matches only." }
    }
    return 0
}

proc ::ffxaka::save_event {args} { flush; return 0 }

# Eggdrop replaces identical bindings; explicitly unregister on reload.
proc ::ffxaka::init {} {
    setudef flag ffxaka
    setudef flag ffxakaquery
    # Remove the old dev.1 channel-sync callback, including on rehash.
    catch {unbind evnt - got-chanlist ::ffxaka::synced}
    foreach {kind flags mask procname} {
        pub     - !aka                ::ffxaka::query
        join    - *                   ::ffxaka::join
        part    - *                   ::ffxaka::leave
        sign    - *                   ::ffxaka::leave
        nick    - *                   ::ffxaka::nickchange
        account - *                   ::ffxaka::accountchange
        evnt    - disconnect-server  ::ffxaka::disconnected
        evnt    - prerehash           ::ffxaka::save_event
        evnt    - prerestart          ::ffxaka::save_event
        evnt    - sigterm             ::ffxaka::save_event
    } {
        catch {unbind $kind $flags $mask $procname}
        if {[catch {bind $kind $flags $mask $procname}]} {
            if {$kind ne "account"} { error "FFX AKA: required bind unavailable: $kind" }
        }
    }
    catch {killutimer ffxaka.tick}
    utimer $::ffxaka::interval ::ffxaka::tick 0 ffxaka.tick
    ::ffxaka::log "v$::ffxaka::version loaded; opt-in tracking and private NOTICE queries."
}
::ffxaka::init
