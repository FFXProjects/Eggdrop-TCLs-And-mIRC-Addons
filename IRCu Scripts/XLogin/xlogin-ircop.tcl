# ============================================================
# FFX PROJECTS
# ============================================================
# Script      : XLogin IRCOp Edition
# Filename    : xlogin-ircop.tcl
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
# Automatic GNUWorld X authentication and IRC Operator login
# for Eggdrop bots running on IRCu-based networks.
#
# IRCOp Edition - Requires an authorized IRC Operator account.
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

    if {[info exists variant] && $variant ne "oper"} {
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

    # Automatic user modes.
    # Set to {} to disable.
    variable modes {+wx}

    # IRC Operator account name (O:Line)
    variable opername {YOUR_OPERNAME}

    # IRC Operator password (O:Line)
    variable operpassword {YOUR_OPERPASSWORD}

    # ========================================================
    # END CONFIGURATION
    # ========================================================
    # Do not edit anything below this line.
    # ========================================================

    variable variant "oper"
    variable version "2.0.0"

    if {![info exists started]} {
        variable started 0
    }

    if {![info exists oper_pending]} {
        variable oper_pending 0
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
    variable opername
    variable operpassword

    if {![info exists ::network]} {
        return 0
    }

    if {![string equal -nocase $network $::network]} {
        return 0
    }

    foreach value [list $service $username $password \
                        $opername $operpassword] {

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

    set login_command "PRIVMSG $service :LOGIN $username $password"

    set oper_command "OPER $opername $operpassword"

    if {[string bytelength $login_command] > 510 ||
        [string bytelength $oper_command] > 510} {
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
# IRC Operator Authentication
# ============================================================

proc ::ffx::xlogin::oper_authenticate {} {

    variable opername
    variable operpassword
    variable oper_pending

    set oper_pending 1

    putserv "OPER $opername $operpassword"

    putlog "FFX XLogin: IRC Operator authentication requested."
}

# ============================================================
# IRC Operator Authentication Success
# Numeric 381 - RPL_YOUREOPER
# ============================================================

proc ::ffx::xlogin::oper_success {from keyword text} {

    variable oper_pending

    if {!$oper_pending} {
        return 0
    }

    set oper_pending 0

    putlog "FFX XLogin: IRC Operator authentication successful."

    return 0
}

# ============================================================
# IRC Operator Authentication Failure
# Numeric 464 - ERR_PASSWDMISMATCH
# Numeric 491 - ERR_NOOPERHOST
# ============================================================

proc ::ffx::xlogin::oper_failure {from keyword text} {

    variable oper_pending

    if {!$oper_pending} {
        return 0
    }

    set oper_pending 0

    switch -- $keyword {

        464 {
            putlog "FFX XLogin: OPER failed - Invalid credentials."
        }

        491 {
            putlog "FFX XLogin: OPER failed - No matching O:Line."
        }
    }

    return 0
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

    oper_authenticate

    return 0
}

# ============================================================
# Server Disconnection Handler
# ============================================================

proc ::ffx::xlogin::on_disconnect {type} {

    variable started
    variable oper_pending

    set started 0
    set oper_pending 0

    return 0
}

# ============================================================
# Event Bindings
# ============================================================

foreach {type mask callback} {

    evnt init-server       ::ffx::xlogin::on_connect
    evnt disconnect-server ::ffx::xlogin::on_disconnect

    raw 381 ::ffx::xlogin::oper_success
    raw 464 ::ffx::xlogin::oper_failure
    raw 491 ::ffx::xlogin::oper_failure

} {

    catch {
        unbind $type - $mask $callback
    }

    bind $type - $mask $callback
}

# ============================================================
# Script Initialization
# ============================================================

putlog "FFX Projects: XLogin IRCOp v2.0.0 Loaded."

# ============================================================
# END OF SCRIPT
# ============================================================

