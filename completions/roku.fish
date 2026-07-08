# Disable standard file fallback completions
complete -c roku -f

# Setup conditions checking the cached type variables
function __fish_roku_is_tv
  test "$_roku_plugin_type" = "tv"
end

# Root level baseline subcommands available globally
complete -c roku -n __fish_use_subcommand -a config -d "Configure or display the targeted device network IP address"
complete -c roku -n __fish_use_subcommand -a redetect -d "Force structural network verification of device type"
complete -c roku -n __fish_use_subcommand -a home -d "Return target environment to home dashboard"
complete -c roku -n __fish_use_subcommand -a apps -d "Query complete structural software installation indexes"
complete -c roku -n __fish_use_subcommand -a active -d "Display real-time processing window visibility parameters"
complete -c roku -n __fish_use_subcommand -a info -d "Dump complete structural hardware information"
complete -c roku -n __fish_use_subcommand -a launch -d "Instantly switch focus to a specific target App ID"

# Hardware specific flags contextually added only if target device is a TV
complete -c roku -n "__fish_use_subcommand; and __fish_roku_is_tv" -a on -d "Instruct target power relay to close state"
complete -c roku -n "__fish_use_subcommand; and __fish_roku_is_tv" -a off -d "Instruct target power relay to drop state"
complete -c roku -n "__fish_use_subcommand; and __fish_roku_is_tv" -a volup -d "Increment internal audio amplifiers"
complete -c roku -n "__fish_use_subcommand; and __fish_roku_is_tv" -a voldown -d "Decrement internal audio amplifiers"
complete -c roku -n "__fish_use_subcommand; and __fish_roku_is_tv" -a mute -d "Toggle system audio gate values"
complete -c roku -n "__fish_use_subcommand; and __fish_roku_is_tv" -a input -d "Manually shift localized physical ports"

# Downstream completions dependent on specific multi-argument subcommands
complete -c roku -n "__fish_seen_subcommand_from input; and __fish_roku_is_tv" -a "hdmi1 hdmi2 hdmi3 hdmi4 av tuner" -d "Target Input Hardware Selector"
