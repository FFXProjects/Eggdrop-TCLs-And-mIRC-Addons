# ============================================================
# FFX PROJECTS
# ============================================================
# Script      : XLogin Standard Edition
# Filename    : xlogin.tcl
# Author      : FireFoX
# Maintainer  : FFX Projects
# Version     : 2.0.0
# Date        : December 2026
# License     : MIT
# SPDX-License-Identifier: MIT
# Copyright   : (c) 2026 FireFoX - FFX Projects
# Website     : https://ffxprojects.site
# GitHub      : https://github.com/FFXProjects/Eggdrop-TCLs
# IRC History : https://irchistory.eu
# Target      : Eggdrop 1.10.x / Tcl 8.6+
# ============================================================
#
# Automatic GNUWorld X authentication for Eggdrop.
#
# Standard Edition - Without IRC Operator Authentication.
#
# Configure the script using the START CONFIGURATION section.
#
# Distributed under the MIT License.
# See the accompanying LICENSE file for full license terms.
#
# Preserving the past, building the future.
#
# ============================================================

namespace eval ::ffx::xlogin {
 if {[info exists variant] && $variant ne "standard"} {
        error "FFX XLogin: Load only one edition per bot."
    }
    # ========================================================
    # START CONFIGURATION
    # ========================================================

    # IRC Network name (as configured in eggdrop.conf)
    variable network {Undernet}

    # GNUWorld X Service address
    variable service {x@channels.undernet.org}

    # X Service account username
    variable username {YOUR_USERNAME}

    # X Service account password
    variable password {YOUR_PASSWORD}

    # User modes to request after sending the login command.
    # Set to {} to disable automatic user modes.
    variable modes {+wx}

    # ========================================================
    # END CONFIGURATION
    # ========================================================
    # Do not edit anything below this line.
    # ========================================================

    if {[info exists variant] && $variant ne "standard"} {
        error "FFX XLogin: Load only one edition per bot."
    }

    variable variant "standard"
    variable version "2.0.0"

    if {![info exists started]} {
        variable started 0
    }
}

# ============================================================
# Input Validation
# ============================================================

proc ::ffx::xlogin::valid_word {value} {

    return [expr {
        [regexp {^[!-~]+$} $value] &&
        [string index $value 0] ne ":"
    }]
}

# ============================================================
# Configuration Validation
# ============================================================

proc ::ffx::xlogin::validate_config {} {

    variable network
    variable service
    variable username
    variable password
    variable modes

    if {![info exists ::network]} {
        return 0
    }

    if {![string equal -nocase $network $::network]} {
        return 0
    }

    foreach value [list $service $username $password] {

        if {![valid_word $value]} {
            return 0
        }

        if {[string match "YOUR_*" $value]} {
            return 0
        }
    }

    if {![regexp {^[A-Za-z][A-Za-z0-9_-]*(@[A-Za-z0-9.-]+)?$} $service]} {
        return 0
    }

    if {$modes ne "" && ![regexp {^\+[wx]+$} $modes]} {
        return 0
    }

    set command "PRIVMSG $service :LOGIN $username $password"

    if {[string bytelength $command] > 510} {
        return 0
    }

    return 1
}

# ============================================================
# GNUWorld X Authentication
# ============================================================

proc ::ffx::xlogin::authenticate {} {

    variable service
    variable username
    variable password
    variable modes

    putserv "PRIVMSG $service :LOGIN $username $password"

    putlog "FFX XLogin: Authentication requested."

    if {$modes ne "" &&
        [info exists ::botnick] &&
        [valid_word $::botnick]} {

        putserv "MODE $::botnick $modes"

        putlog "FFX XLogin: User modes requested ($modes)."
    }
}

# ============================================================
# Server Connection Handler
# ============================================================

proc ::ffx::xlogin::on_connect {type} {

    variable started

    if {$started} {
        return 0
    }

    if {![validate_config]} {

        putlog "FFX XLogin: Invalid configuration or network mismatch."

        return 0
    }

    set started 1

    authenticate

    return 0
}

# ============================================================
# Server Disconnection Handler
# ============================================================

proc ::ffx::xlogin::on_disconnect {type} {

    variable started

    set started 0

    return 0
}

# ============================================================
# Event Bindings
# ============================================================

catch {
    unbind evnt - init-server ::ffx::xlogin::on_connect
}

catch {
    unbind evnt - disconnect-server ::ffx::xlogin::on_disconnect
}

bind evnt - init-server ::ffx::xlogin::on_connect

bind evnt - disconnect-server ::ffx::xlogin::on_disconnect

# ============================================================
# Script Initialization
# ============================================================

putlog "FFX Projects: XLogin Standard v2.0.0 Loaded."

# ============================================================
# END OF SCRIPT
# ============================================================
