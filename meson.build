project('edopro', ['c', 'cpp'],
	license : 'AGPL-3.0-or-later',
	default_options : ['cpp_std=c++17', 'warning_level=3', 'cpp_rtti=false'],
	version : '41.0.2',
)

#meson doesn't pass no-rtti flag to objcpp sources
if get_option('cpp_rtti') == false
	add_project_arguments('-fno-rtti', language: 'objcpp')
endif

if host_machine.system() == 'windows'
	add_global_arguments('-municode', '-DUNICODE', '-D_UNICODE', language: ['c','cpp'])
	add_global_link_arguments('-municode', language: ['c','cpp'])
endif

ocgcore_proj = subproject('ocgcore', default_options: ['default_library=static'])
ocgcore = ocgcore_proj.get_variable('ocgcore_dep')

irrlicht_dep = dependency('irrlicht_edopro', fallback: ['Irrlicht', 'irrlicht_dep'], default_options: ['default_library=static'])

bundled_font_dep = dependency('', required: false)
if get_option('bundled-font') != ''
	prog_lua = find_program('lua', 'lua5.5', 'lua5.4', 'lua5.3', 'lua5.2', 'lua5.1')
	bundled_font_c = custom_target(
		'bundled_font',
		input: files('tools/bin2c.lua', get_option('bundled-font')),
		output: 'bundled_font.cpp',
		command: [
			prog_lua, '@INPUT0@', '@INPUT1@', '@OUTPUT@',
		]
	)
	bundled_font_dep = declare_dependency(sources: bundled_font_c)
endif

mingw_overwrites_dep = dependency('', required: false)
if get_option('mingw-nt4-overwrites')
	subdir('overwrites-mingw')
endif

freetype2_dep = dependency('freetype2')
libgit2_dep = dependency('libgit2')
fmt_dep = dependency('fmt')
if host_machine.system() == 'windows'
	libevent_dep = dependency('libevent')
else
	libevent_dep = dependency('libevent_pthreads')
endif
nlohmann_dep = dependency('nlohmann_json')
curl_dep = dependency('libcurl')
sqlite3_dep = dependency('sqlite3')

sounds = get_option('sound')
sound_deps = []
if sounds.contains('sfml')
	subdir('sfAudio')
	sound_deps += sfml_dep
endif
if sounds.contains('sdl-mixer')
	sound_deps += dependency('SDL2_mixer')
elif sounds.contains('sdl3-mixer')
	sound_deps += dependency('sdl3-mixer')
endif
if host_machine.system() == 'darwin' and sounds.contains('miniaudio')
	sound_deps += dependency('appleframeworks', modules: 'CoreAudio')
	sound_deps += dependency('appleframeworks', modules: 'AudioToolbox')
	if host_machine.subsystem() == 'macos'
		sound_deps += dependency('appleframeworks', modules: 'AudioUnit')
	else
		sound_deps += dependency('appleframeworks', modules: 'AVFoundation')
	endif
endif

subdir('gframe')
