# Initialize universal configuration blocks cleanly
# We use namespaced universal variables so they persist across shell restarts.
if not set -q _roku_plugin_ip
  set -U _roku_plugin_ip ""
end

if not set -q _roku_plugin_type
  set -U _roku_plugin_type "" # Can be 'tv', 'player', or ''
end
