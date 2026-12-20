; ============================================================
; FFX PROJECTS | IRCHISTORY.EU
; FFX mIRC Ban System v1.0.0 (unified Global & Channel release candidate)
; Developer: George (aka FireFoX) | FFX Projects
; Project Website: https://irchistory.eu
; Developer Site: https://ffxprojects.site
; Preserving the past, building the future.
; Where it all begun... IRC is still here.
; ============================================================
; Replace the earlier ffx-admin.mrc Remote script, do not load both.
; /ffxadminsetup   - configure the current IRC connection
; /ffxbanlive      - enable actual command sending on this connection
; /ffxbanpreview   - return to preview mode
; Requires FFX Ban System v2.0.0 (bansystem.tcl), global Eggdrop flag +M.
; Empty #Channel = global; nonempty #Channel = channel scope only.
; Channel popup Show Banlist always requests the global list.
; The dialog Show Banlist follows the selected scope (stored bans only).
; Default dropdown: 24h global / 4h channel, sent explicitly.
; Server-side permissions and ban validation remain authoritative.
; No IRC commands are sent on load, startup or dialog initialization.
; Live toggle: explicit activation for the configured connection only.
; Live actions send immediately; no per-command confirmation.

on *:LOAD:{ ffxban_reset }
on *:START:{ ffxban_reset }
on *:UNLOAD:{ ffxban_reset }
on *:DISCONNECT:{
  if ($cid == %ffxban_ctx_cid) ffxban_close
  if ($cid == %ffxban_live_cid) unset %ffxban_live_cid
}

menu nicklist {
  FFX Ban System:ffxban_open
}
menu channel {
  $ffxban_menu:ffxban_list_only
  $ffxban_dialog_menu:ffxban_open_panel
}

; Native modeless dialog. Coordinates are in dialog base units.
dialog ffxban_panel {
  title "FFX Ban System v1.0.0"
  size -1 -1 276 204
  option dbu
  text "FFX BAN SYSTEM", 1, 8 6 260 11, center
  text "FFX Projects | IRCHistory.eu", 2, 8 18 260 10, center
  box "Ban details", 3, 7 31 262 98
  text "Selected Nick:", 4, 14 43 90 9
  edit "", 5, 110 40 151 13, read autohs
  text "#Channel (Optional):", 6, 14 60 90 9
  edit "", 7, 110 57 151 13, autohs limit 100
  text "Reason:", 8, 14 77 90 9
  edit "", 9, 110 74 151 13, autohs limit 120
  text "Duration:", 10, 14 94 90 9
  combo 11, 110 91 151 85, drop
  text "Hostmask (For UnBan):", 12, 14 111 94 9
  edit "", 13, 110 108 151 13, autohs limit 150
  button "Global Ban", 20, 8 135 128 15
  button "Channel Ban", 24, 8 135 128 15, hide disable
  button "Nickname Ban", 21, 140 135 128 15
  button "Remove Ban", 22, 8 153 128 15
  button "Show Banlist", 23, 140 153 128 15
  text "", 30, 8 172 260 10, center
  text "", 31, 8 186 125 10
  button "Live: OFF", 33, 137 184 73 14
  button "Close", 32, 219 184 49 14, cancel
}

alias -l ffxban_close {
  if ($dialog(ffxban_panel)) dialog -x ffxban_panel
  unset %ffxban_ctx_*
}
alias -l ffxban_reset {
  ffxban_close
  unset %ffxban_live_cid
}

; Keep the profile variable names from the earlier administration addon.
alias ffxadminsetup {
  if ($status != connected) {
    echo -a [FFX Ban] Connect to the intended IRC server first.
    return
  }
  var %c = $cid, %s = $server, %n = $network
  var %room = $input(Enter the Eggdrop control channel.,eo,,FFX Ban System,$iif(%ffxadm_control,%ffxadm_control,#rmmbotlot))
  if (%room == $null) return
  if (!$ffxban_channelvalid(%room)) {
    echo -a [FFX Ban] Invalid control channel.
    return
  }
  if (!$input($+(Server: $chr(32),%s,$crlf,Network: $chr(32),%n,$crlf,Control channel: $chr(32),%room,$crlf,$crlf,Save this profile?),y,,FFX Ban System)) return
  if (($status != connected) || ($cid != %c) || ($server != %s) || ($network != %n)) return
  ffxban_reset
  set -n %ffxadm_network %n
  set -n %ffxadm_server %s
  set -n %ffxadm_control %room
  echo -a [FFX Ban] Profile saved. Preview mode. Use /ffxbanlive to enable actual commands.
}

alias -l ffxban_channelvalid {
  if ($len($1-) > 100) return 0
  return $regex($1-,/^[#&][^\x00-\x20\x7f\x2c:]+$/)
}
alias -l ffxban_nickvalid {
  if ($len($1-) > 63) return 0
  return $regex($1-,/^[A-Za-z_\x5b\x5c\x5d\x60\x5e\x7b\x7c\x7d][A-Za-z0-9_\x5b\x5c\x5d\x60\x5e\x7b\x7c\x7d-]*$/)
}
alias -l ffxban_maskvalid {
  if ($len($1-) > 150) return 0
  return $regex($1-,/^[A-Za-z0-9_\x5b\x5c\x5d\x60\x5e\x7b\x7c\x7d*?-]+![A-Za-z0-9~_.?*-]+@[A-Za-z0-9._:*?-]+$/)
}
alias -l ffxban_ready {
  if (($status != connected) || (%ffxadm_server == $null) || (%ffxadm_control == $null)) return 0
  if (($server != %ffxadm_server) || ($network != %ffxadm_network)) return 0
  if (!$ffxban_channelvalid(%ffxadm_control)) return 0
  if ($me !ison %ffxadm_control) return 0
  return 1
}
alias -l ffxban_menu {
  if ($chan == $null) return
  if (!$ffxban_ready) return
  return Show Banlist $+ $chr(32) $+ $chr(40) $+ %ffxadm_control $+ $chr(41)
}
alias -l ffxban_dialog_menu {
  if ($chan == $null) return
  if (!$ffxban_ready) return
  return Show Ban System Dialog
}
alias ffxbanpreview {
  unset %ffxban_live_cid
  if ($dialog(ffxban_panel)) ffxban_refresh
  echo -a [FFX Ban] Preview mode. No commands are sent.
}
alias ffxbanlive {
  if (!$ffxban_ready) {
    echo -a [FFX Ban] Run /ffxadminsetup and join the configured control channel first.
    return
  }
  var %c = $cid, %s = $server, %r = %ffxadm_control
  if (!$input($+(Enable live commands on $chr(32),%s,$chr(32),%r,?),y,,FFX Ban System)) return
  if ((!$ffxban_ready) || ($cid != %c) || ($server != %s) || (%ffxadm_control != %r)) return
  set %ffxban_live_cid %c
  if ($dialog(ffxban_panel)) ffxban_refresh
  echo -a [FFX Ban] Live mode enabled. Ban and unban actions send immediately.
}

alias -l ffxban_open {
  if (!$ffxban_ready) {
    echo -a [FFX Ban] Run /ffxadminsetup and join the configured control channel first.
    return
  }
  if ($snick($chan,0) != 1) {
    echo -a [FFX Ban] Select exactly one nickname.
    return
  }
  var %target = $snick($chan,1)
  if (!$ffxban_nickvalid(%target)) return
  if ($dialog(ffxban_panel)) {
    dialog -v ffxban_panel
    echo -a [FFX Ban] Close the existing dialog before selecting another nickname.
    return
  }
  set %ffxban_ctx_cid $cid
  set -n %ffxban_ctx_server $server
  set -n %ffxban_ctx_control %ffxadm_control
  set -n %ffxban_ctx_nick %target
  set -n %ffxban_ctx_room $chan
  dialog -m ffxban_panel ffxban_panel
}

; Channel menu: list bans without opening or changing a dialog.
alias -l ffxban_list_only {
  if (!$ffxban_ready) {
    echo -a [FFX Ban] Run /ffxadminsetup and join the configured control channel first.
    return
  }
  ffxban_send !gbanlist
}

; Channel menu: open a panel without requesting the banlist.
; All requests stay on the configured connection and control channel.
alias -l ffxban_open_panel {
  if (!$ffxban_ready) {
    echo -a [FFX Ban] Run /ffxadminsetup and join the configured control channel first.
    return
  }
  if ($dialog(ffxban_panel)) {
    if ((%ffxban_ctx_cid != $cid) || (%ffxban_ctx_server != $server) || (%ffxban_ctx_control != %ffxadm_control)) {
      ffxban_error Close the existing dialog before opening it on another connection.
      return
    }
    dialog -v ffxban_panel
  }
  else {
    unset %ffxban_ctx_*
    set %ffxban_ctx_cid $cid
    set -n %ffxban_ctx_server $server
    set -n %ffxban_ctx_control %ffxadm_control
    set -n %ffxban_ctx_room $chan
    dialog -m ffxban_panel ffxban_panel
  }
}

on *:DIALOG:ffxban_panel:init:0:{
  did -a $dname 5 $iif(%ffxban_ctx_nick == $null,No nickname selected,%ffxban_ctx_nick)
  did -a $dname 11 15 minutes
  did -a $dname 11 30 minutes
  did -a $dname 11 1 hour
  did -a $dname 11 6 hours
  did -a $dname 11 12 hours
  did -a $dname 11 24 hours
  did -a $dname 11 48 hours
  did -a $dname 11 7 days
  did -a $dname 11 30 days
  did -a $dname 11 Permanent
  did -a $dname 11 Custom duration
  did -a $dname 11 Default (24h Global / 4h Channel)
  did -c $dname 11 12
  ffxban_refresh
}
on *:DIALOG:ffxban_panel:edit:7:{ ffxban_refresh }
on *:DIALOG:ffxban_panel:sclick:20-24:{ ffxban_action $did }
on *:DIALOG:ffxban_panel:sclick:33:{ ffxban_toggle }
on *:DIALOG:ffxban_panel:close:0:{ unset %ffxban_ctx_* }

; Toggle only the connection captured when this dialog was opened.
alias -l ffxban_toggle {
  if (!$dialog(ffxban_panel)) return
  if (%ffxban_ctx_cid == $null) return
  if (%ffxban_live_cid == %ffxban_ctx_cid) {
    ffxbanpreview
    return
  }
  if ($scid(%ffxban_ctx_cid).status != connected) {
    ffxban_error Connection unavailable. Reopen the dialog.
    return
  }
  scid %ffxban_ctx_cid
  if ((!$ffxban_ready) || ($server != %ffxban_ctx_server) || (%ffxadm_control != %ffxban_ctx_control)) {
    ffxban_error Connection or profile changed. Reopen the dialog.
    return
  }
  set %ffxban_live_cid %ffxban_ctx_cid
  ffxban_refresh
  echo -a [FFX Ban] Live mode enabled. Commands send immediately.
}

alias -l ffxban_refresh {
  if (!$dialog(ffxban_panel)) return
  var %scope = $did(ffxban_panel,7).text
  ; Never fall back to a global action when a channel has been entered.
  if (%scope != $null) {
    did -bh ffxban_panel 20
    did -v ffxban_panel 24
    if (!$ffxban_channelvalid(%scope)) {
      did -b ffxban_panel 21,22,23,24
      did -ra ffxban_panel 30 Enter a valid channel name or clear the field for global scope.
    }
    else {
      did -e ffxban_panel 22,23
      if (%ffxban_ctx_nick == $null) {
        did -b ffxban_panel 21,24
        did -ra ffxban_panel 30 Channel scope - enter an exact mask to remove a ban.
      }
      else {
        did -e ffxban_panel 21,24
        did -ra ffxban_panel 30 Channel scope - applies only to %scope $+ .
      }
    }
  }
  else {
    did -bh ffxban_panel 24
    did -ve ffxban_panel 20
    did -e ffxban_panel 22,23
    if (%ffxban_ctx_nick == $null) {
      did -b ffxban_panel 20,21
      did -ra ffxban_panel 30 Banlist mode - enter an exact mask to remove a ban.
    }
    else {
      did -e ffxban_panel 21
      did -ra ffxban_panel 30 Global scope - applies to the bot's managed channels.
    }
  }
  did -ra ffxban_panel 31 Control: %ffxban_ctx_control - $iif(%ffxban_ctx_cid == %ffxban_live_cid,Live,Preview)
  did -ra ffxban_panel 33 $iif(%ffxban_ctx_cid == %ffxban_live_cid,Live: ON,Live: OFF)
}
alias -l ffxban_error {
  noop $input($1-,o,,FFX Ban System)
}

; Return a backend duration token, or $null for invalid input.
alias -l ffxban_duration {
  ; Avoid literal commas in mIRC identifier arguments (regex quantifiers).
  if (($len($1-) < 2) || ($len($1-) > 7)) return
  if (!$regex($1-,/^[1-9][0-9]*[mhd]$/i)) return
  var %amount = $left($1-,-1), %unit = $lower($right($1-,1))
  var %factor = $iif(%unit == d,1440,$iif(%unit == h,60,1))
  if ($calc(%amount * %factor) > 43200) return
  return $+(%amount,%unit)
}

alias -l ffxban_action {
  if (!$dialog(ffxban_panel)) return
  if (%ffxban_ctx_cid == $null) return
  if ($scid(%ffxban_ctx_cid).status != connected) {
    ffxban_error Connection unavailable. Reopen the dialog.
    return
  }
  ; Switch context only; never pass user text as a /scid command.
  scid %ffxban_ctx_cid
  if ((!$ffxban_ready) || ($server != %ffxban_ctx_server) || (%ffxadm_control != %ffxban_ctx_control)) {
    ffxban_error Connection or profile changed. Reopen the dialog.
    return
  }
  var %scope = $did(ffxban_panel,7).text
  if ((%scope != $null) && (!$ffxban_channelvalid(%scope))) {
    ffxban_error Invalid channel. Clear the field only if you intend a global action.
    return
  }
  if ($1 == 23) {
    if (%scope != $null) ffxban_send !cbanlist %scope
    else ffxban_send !gbanlist
    return
  }
  if ($1 == 22) {
    var %mask = $did(ffxban_panel,13).text
    if (!$ffxban_maskvalid(%mask)) {
      ffxban_error Enter one exact nick!user@host mask from the selected banlist or channel modes.
      return
    }
    if (%scope != $null) ffxban_send !acuban %scope %mask
    else ffxban_send !aguban %mask
    return
  }
  if (($1 != 20) && ($1 != 21) && ($1 != 24)) return
  ; Reject a stale scope/button event instead of changing its meaning.
  if ((($1 == 20) && (%scope != $null)) || (($1 == 24) && (%scope == $null))) return
  if (%ffxban_ctx_nick == $null) {
    ffxban_error Select a nickname from the nicklist to create a ban.
    return
  }
  var %target = %ffxban_ctx_nick, %reason = $did(ffxban_panel,9).text
  if ((!$ffxban_nickvalid(%target)) || (%target == $me) || (!$nick(%ffxban_ctx_room,%target))) {
    ffxban_error Target is no longer a valid selected user in the original channel.
    return
  }
  if ((%reason == $null) || (!$regex(%reason,/\S/)) || ($regex(%reason,/^\s*@|[\x00-\x1f\x7f]/)) || ($len($utfencode(%reason)) > 120)) {
    ffxban_error Enter a reason of 1-120 UTF-8 bytes without control characters or a leading @.
    return
  }
  var %choice = $did(ffxban_panel,11).sel
  if (%choice == 10) {
    if (%scope != $null) ffxban_send $iif($1 == 24,!pcban,!pcnban) %scope %target %reason
    else ffxban_send $iif($1 == 20,!pgban,!pnban) %target %reason
    return
  }
  var %duration = $gettok(15m 30m 1h 6h 12h 24h 48h 7d 30d,%choice,32)
  if (%choice == 12) {
    var %duration = $iif(%scope == $null,24h,4h)
  }
  if (%choice == 11) {
    ; Recheck captured context after the modal custom duration prompt.
    var %c = $cid, %s = $server, %r = %ffxadm_control, %origin = %ffxban_ctx_room, %live = %ffxban_live_cid
    var %custom = $input(Enter duration (e.g. 45m / 3h / 5d).,eo,,FFX Ban System,$iif(%scope == $null,24h,4h))
    if (%custom == $null) return
    if ((!$dialog(ffxban_panel)) || (%ffxban_ctx_cid != %c) || (%ffxban_ctx_server != %s) || (%ffxban_ctx_control != %r) || (%ffxban_ctx_room != %origin) || (%ffxban_ctx_nick != %target) || (%ffxban_live_cid != %live)) return
    if (($did(ffxban_panel,7).text != %scope) || ($did(ffxban_panel,9).text != %reason)) return
    if ($scid(%c).status != connected) return
    scid %c
    if ((!$ffxban_ready) || ($server != %s) || (%ffxadm_control != %r) || (!$nick(%origin,%target))) return
    var %duration = %custom
  }
  var %validated = $ffxban_duration(%duration)
  if (%validated == $null) {
    ffxban_error Select a valid duration from 1 minute to 30 days.
    return
  }
  if (%scope != $null) ffxban_send $iif($1 == 24,!acban,!cnban) %scope %target %validated %reason
  else ffxban_send $iif($1 == 20,!agban,!anban) %target %validated %reason
}

alias -l ffxban_send {
  if (!$ffxban_ready) {
    echo -a [FFX Ban] Wrong connection or control channel unavailable.
    return
  }
  if (!$istok(!agban !pgban !anban !pnban !aguban !gbanlist !acban !pcban !cnban !pcnban !acuban !cbanlist,$1,32)) return
  if (($regex($1-,/[\x00-\x1f\x7f]/)) || ($len($utfencode($1-)) > 400)) return
  if (%ffxban_live_cid != $cid) {
    echo -a [FFX Ban Preview] %ffxadm_control $+ : $1-
    return
  }
  var %c = $cid, %s = $server, %r = %ffxadm_control
  if ((!$ffxban_ready) || ($cid != %c) || ($server != %s) || (%ffxadm_control != %r) || (%ffxban_live_cid != %c)) return
  ; Do not use /eval, /timer, or a command argument to /scid for user text.
  !msg %r $1-
}
