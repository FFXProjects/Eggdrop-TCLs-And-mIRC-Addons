# FFX YouTube v0.1.0-alpha
# FFX Projects | IRCHistory.eu
# Inspired by YouTube Title 2.0.5 by BLaCkShaDoW (tclscripts.net).
#
# English reply labels; video title and uploader retain their original language.
# No API key, PHP, database or video download.
# Requires Eggdrop with Tcl 8.6, yt-dlp and GNU timeout (Linux).
# Enable:  .chanset #channel +ytitle
# Disable: .chanset #channel -ytitle

namespace eval ::ffxyoutube {
    # SETTINGS
    # Use an absolute executable or wrapper path when Eggdrop has a restricted PATH.
    variable executable "yt-dlp"
    variable cooldown 5
    variable timeout 20

    # Preserve an outstanding request across rehashes.
    variable active
    variable buffer
    variable last
    if {![info exists active]} { set active "" }
    if {![info exists buffer]} { set buffer "" }
    array set last {}
}

setudef flag ytitle

proc ::ffxyoutube::video_url {word} {
    set word [string trim $word {<>()[]{}"'.,!?}]
    if {[regexp -nocase {^(?:https?://)?(?:(?:www|m|music)\.)?youtube\.com/watch\?([^#]+)} $word -> query]} {
        if {![regexp {(?:^|&)v=([A-Za-z0-9_-]{11})(?:&|$)} $query -> id]} {
            return ""
        }
    } elseif {![regexp -nocase {^(?:https?://)?(?:www\.)?youtu\.be/([A-Za-z0-9_-]{11})(?:[?/#]|$)} $word -> id] &&
              ![regexp -nocase {^(?:https?://)?(?:(?:www|m)\.)?youtube\.com/(?:shorts|live)/([A-Za-z0-9_-]{11})(?:[?/#]|$)} $word -> id]} {
        return ""
    }
    return "https://www.youtube.com/watch?v=$id"
}

proc ::ffxyoutube::message {nick host hand chan text} {
    if {![validchan $chan] || ![channel get $chan ytitle] || [isbotnick $nick]} {
        return 0
    }
    foreach word [regexp -all -inline {\S+} $text] {
        set url [video_url $word]
        if {$url ne ""} {
            request $chan $url
            break
        }
    }
    return 0
}

proc ::ffxyoutube::action {nick host hand dest keyword text} {
    message $nick $host $hand $dest $text
    return 0
}

proc ::ffxyoutube::request {chan url} {
    variable executable
    variable cooldown
    variable timeout
    variable active
    variable buffer
    variable last

    set key [string tolower $chan]
    set now [clock seconds]
    if {$active ne "" ||
        ([info exists last($key)] && $now - $last($key) < $cooldown)} {
        return
    }

    set tool [auto_execok $executable]
    set runner [auto_execok timeout]
    set last($key) $now
    if {$tool eq "" || $runner eq ""} {
        putlog "FFX YouTube: yt-dlp or GNU timeout is not installed."
        return
    }

    # The validated canonical video URL is the only user-controlled argument.
    # No shell interpolation, downloads, config files or playlists.
    set template "FFX_YOUTUBE\u001f%(title)s\u001f%(channel,uploader)s\u001f%(duration_string)s"
    set command [list | {*}$runner --kill-after=2s "${timeout}s" \
        {*}$tool --ignore-config --simulate --no-playlist --no-warnings \
        --no-progress --no-cache-dir --ignore-no-formats-error \
        --socket-timeout 5 --retries 0 --extractor-retries 0 \
        --encoding utf-8 --output-na-placeholder N/A --print $template \
        -- $url 2>/dev/null]

    if {[catch {open $command r} pipe]} {
        putlog "FFX YouTube: metadata lookup could not start."
        return
    }

    set active $pipe
    set buffer ""
    if {[catch {
        fconfigure $pipe -blocking 0 -encoding utf-8 -translation lf
        fileevent $pipe readable [list ::ffxyoutube::readable $pipe $chan]
    }]} {
        finish $pipe $chan 0
    }
}

proc ::ffxyoutube::clean {value limit} {
    regsub -all {[\x00-\x1f\x7f]} $value " " value
    set value [string trim $value]
    while {[string length [encoding convertto utf-8 $value]] > $limit} {
        set value [string range $value 0 end-1]
    }
    return $value
}

proc ::ffxyoutube::format_reply {raw} {
    set parts [split [string trim $raw] "\u001f"]
    if {[llength $parts] != 4 || [lindex $parts 0] ne "FFX_YOUTUBE"} {
        return ""
    }
    lassign $parts marker title uploader duration
    set title [clean $title 220]
    set uploader [clean $uploader 70]
    set duration [string trim $duration]
    if {$title eq "" || $title eq "N/A"} { return "" }
    if {![regexp {^[0-9]+(?::[0-9]{2}){1,2}$} $duration]} {
        set duration "N/A"
    }
    if {$uploader eq ""} { set uploader "N/A" }
    return "\002\00300,04\[YouTube\]\017 $title | Uploaded by: $uploader | Duration: $duration"
}

proc ::ffxyoutube::readable {pipe chan} {
    variable active
    variable buffer
    if {$pipe ne $active} { return }
    if {[catch {read $pipe 4096} data]} {
        finish $pipe $chan 0
        return
    }
    append buffer $data
    if {[string length $buffer] > 8192} {
        finish $pipe $chan 0
    } elseif {[eof $pipe]} {
        finish $pipe $chan 1
    }
}

proc ::ffxyoutube::finish {pipe chan success} {
    variable active
    variable buffer
    if {$pipe ne $active} { return }
    catch {fileevent $pipe readable {}}
    catch {close $pipe}
    set active ""
    set reply ""
    if {$success} { set reply [format_reply $buffer] }
    set buffer ""
    if {$reply eq ""} {
        putlog "FFX YouTube: metadata unavailable or lookup timed out."
        return
    }
    if {[validchan $chan] && [botonchan $chan] && [channel get $chan ytitle]} {
        puthelp "PRIVMSG $chan :$reply"
    }
}

catch {unbind pubm - * ::ffxyoutube::message}
catch {unbind ctcp - ACTION ::ffxyoutube::action}
bind pubm - * ::ffxyoutube::message
bind ctcp - ACTION ::ffxyoutube::action

putlog "FFX YouTube v0.1.0-alpha loaded (title, uploader, duration)."
if {[auto_execok $::ffxyoutube::executable] eq "" || [auto_execok timeout] eq ""} {
    putlog "FFX YouTube: install yt-dlp and GNU timeout before enabling."
}
