function roku --description "Control Roku devices via ECP"
  # --- ARGUMENT PARSING ---
  set -l options h/help
  argparse $options -- $argv
  or return 1

  # Handle base help command or empty execution
  if set -q _flag_help; or test (count $argv) -eq 0
    _roku_help
    return 0
  end

  set -l cmd $argv[1]
  set -l arg $argv[2]

  # --- CONFIGURATION COMMANDS ---
  if test "$cmd" = "config"
    if test -z "$arg"
      if test -n "$_roku_plugin_ip"
        echo "Current Roku Target IP: $_roku_plugin_ip ($_roku_plugin_type)"
      else
        echo "No Roku IP set. Usage: roku config <IP_ADDRESS>"
      end
      return 0
    end
    set -U _roku_plugin_ip "$arg"
    set -U _roku_plugin_type "" # Clear type to trigger re-detection
    echo "Roku Target IP set to: $_roku_plugin_ip"
    _roku_detect_device
    return 0
  end

  if test "$cmd" = "redetect"
    _roku_detect_device
    return 0
  end

  # --- PRE-FLIGHT CHECK ---
  if test -z "$_roku_plugin_ip"
    echo "Error: Roku IP target is unset."
    echo "Please configure it first using: roku config <IP_ADDRESS>"
    return 1
  end

  # Auto-detect if IP is known but device type cache is unpopulated
  if test -z "$_roku_plugin_type"
    _roku_detect_device; or return 1
  end

  # --- EXECUTION ROUTING ---
  set -l base_url "http://$_roku_plugin_ip:8060"

  switch $cmd
    case on
      _roku_assert_tv_only $cmd; or return 1
      curl -s -X POST -H "Content-Length: 0" "$base_url/keypress/PowerOn"
    case off
      _roku_assert_tv_only $cmd; or return 1
      curl -s -X POST -H "Content-Length: 0" "$base_url/keypress/PowerOff"
    case volup
      _roku_assert_tv_only $cmd; or return 1
      curl -s -X POST -H "Content-Length: 0" "$base_url/keypress/VolumeUp"
    case voldown
      _roku_assert_tv_only $cmd; or return 1
      curl -s -X POST -H "Content-Length: 0" "$base_url/keypress/VolumeDown"
    case mute
      _roku_assert_tv_only $cmd; or return 1
      curl -s -X POST -H "Content-Length: 0" "$base_url/keypress/VolumeMute"
    case input
      _roku_assert_tv_only $cmd; or return 1
      if test -z "$arg"
        echo "Error: Missing input source (e.g., hdmi1, tuner)"
        return 1
      end
      switch $arg
        case hdmi1; set arg "InputHDMI1"
        case hdmi2; set arg "InputHDMI2"
        case hdmi3; set arg "InputHDMI3"
        case hdmi4; set arg "InputHDMI4"
        case av;    set arg "InputAV1"
        case tuner; set arg "InputTuner"
        case *
          echo "Unknown input: $arg"
          return 1
      end
      curl -s -X POST -H "Content-Length: 0" "$base_url/keypress/$arg"
    case home
      curl -s -X POST -H "Content-Length: 0" "$base_url/keypress/Home"
    case apps
      curl -s "$base_url/query/apps"
    case active
      curl -s "$base_url/query/active-app"
    case info
      curl -s "$base_url/query/device-info"
    case launch
      if test -z "$arg"
        echo "Error: Missing App ID"
        return 1
      end
      curl -s -X POST -H "Content-Length: 0" "$base_url/launch/$arg"
    case *
      echo "Unknown command: $cmd"
      return 1
  end
end

# --- HELPER FUNCTIONS ---

function _roku_detect_device -d "Query device-info to determine and cache device features"
  echo "Probing Roku device at $_roku_plugin_ip..."
  set -l response (curl --max-time 3 -s "http://$_roku_plugin_ip:8060/query/device-info")
  
  if test $status -ne 0; or test -z "$response"
    echo "Error: Unable to connect to Roku device at $_roku_plugin_ip"
    return 1
  end

  # Parse XML tags safely using pure string pattern matching
  if string match -q "*<is-tv>true</is-tv>*" "$response"; or string match -q "*<supports-tv-power-control>true</supports-tv-power-control>*" "$response"
    set -U _roku_plugin_type "tv"
    echo "Device identified and cached as: Roku TV"
  else
    set -U _roku_plugin_type "player"
    echo "Device identified and cached as: Roku Streaming Player"
  end
end

function _roku_assert_tv_only
  if test "$_roku_plugin_type" = "player"
    echo "Error: Command '$argv[1]' is only supported on integrated Roku TVs."
    echo "Your target device is cached as a standalone Roku Player."
    return 1
  end
  return 0
end

function _roku_help
  echo "Roku ECP CLI Controller"
  echo "Usage: roku <command> [arguments]"
  echo ""
  echo "Global Settings Commands:"
  echo "  config <IP>  Set the targeted Roku device IP"
  echo "  redetect     Force clear and re-query device capability profiles"
  echo ""
  echo "Universal Infrastructure Commands:"
  echo "  home         Go to the home screen"
  echo "  apps         List installed applications and IDs"
  echo "  active       Show currently focused app payload"
  echo "  info         Print complete hardware metadata payload"
  echo "  launch <id>  Open a target application via its discrete catalog ID"
  
  if test "$_roku_plugin_type" = "tv"
    echo ""
    echo "Hardware Commands (Available for your Roku TV):"
    echo "  on           Power on the TV"
    echo "  off          Power off the TV"
    echo "  volup        Increase sound amplitude"
    echo "  voldown      Decrease sound amplitude"
    echo "  mute         Toggle volume dampening"
    echo "  input <src>  Switch active display input (hdmi1, hdmi2, hdmi3, hdmi4, av, tuner)"
  else if test "$_roku_plugin_type" = ""
    echo ""
    echo "Note: Setup your hardware IP with 'roku config <IP>' to view device-specific commands."
  end
end
