-- YouTube -> OBS Sync (OBS script)
-- Add via OBS: Tools > Scripts > "+" > pick this file.
-- It starts the local server automatically when OBS opens,
-- and has a button to add the "YouTube Player" source to your scene.

obs = obslua

local PORT = 8790
local SOURCE_NAME = "YouTube Player"
local width, height = 1920, 1080

local function dir()
  return (script_path():gsub("/", "\\"))
end

local function start_server()
  local vbs = dir() .. "start-server-hidden.vbs"
  os.execute('start "" wscript.exe "' .. vbs .. '"')
end

local function add_source(props, prop)
  local scene_src = obs.obs_frontend_get_current_scene()
  if scene_src == nil then return false end
  local scene = obs.obs_scene_from_source(scene_src)

  local item = obs.obs_scene_find_source(scene, SOURCE_NAME)
  if item == nil then
    local src = obs.obs_get_source_by_name(SOURCE_NAME)
    if src == nil then
      local s = obs.obs_data_create()
      obs.obs_data_set_string(s, "url", "http://localhost:" .. PORT .. "/")
      obs.obs_data_set_int(s, "width", width)
      obs.obs_data_set_int(s, "height", height)
      obs.obs_data_set_bool(s, "reroute_audio", true)   -- "Control audio via OBS"
      obs.obs_data_set_bool(s, "shutdown", false)
      obs.obs_data_set_bool(s, "restart_when_active", false)
      src = obs.obs_source_create("browser_source", SOURCE_NAME, s, nil)
      obs.obs_data_release(s)
    end
    obs.obs_scene_add(scene, src)
    obs.obs_source_release(src)
  end
  obs.obs_source_release(scene_src)
  return false
end

local function restart_server(props, prop)
  start_server()
  return false
end

function script_description()
  return [[<h3>YouTube &rarr; OBS Sync</h3>
<p>Play video di YouTube (Chrome) &rarr; video tu keluar full screen dalam OBS.</p>
<p>1. Server start sendiri bila OBS dibuka.<br>
2. Tekan butang <b>Tambah YouTube Player ke scene</b> (sekali je).<br>
3. Pasang extension Chrome dalam folder <i>chrome-extension</i>.</p>]]
end

function script_properties()
  local p = obs.obs_properties_create()
  obs.obs_properties_add_button(p, "add_src", "Tambah YouTube Player ke scene", add_source)
  obs.obs_properties_add_button(p, "restart", "Start server semula", restart_server)
  return p
end

function script_load(settings)
  start_server()
end
