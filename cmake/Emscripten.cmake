# Web builds (Emscripten -> WebAssembly + WebGL2), as the engine's cmake/Emscripten.cmake (its flags, link options and
# SDL audio output; here for the gt4r target). Included from CMakeLists.txt before the dependencies: the compile flags
# at once (every object, SDL's and libchdr's too, is built with -pthread), the link options once the target exists.
#
#   emcmake cmake -S . -B build-web -G Ninja -DCMAKE_BUILD_TYPE=Release
#   cmake --build build-web --target gt4r
#
# web/ (the page that starts the game) goes beside gt4r.js and gt4r.wasm.

# -fwasm-exceptions: the engine throws and catches (Disc::open); without it Emscripten aborts at the first catch.
set(_web_flags "-pthread -msimd128 -ffp-contract=off -fwasm-exceptions")
string(APPEND CMAKE_C_FLAGS " ${_web_flags}")
string(APPEND CMAKE_CXX_FLAGS " ${_web_flags}")
set(GT4R_BUILD_TOOLS OFF CACHE BOOL "" FORCE)
set(GT4R_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(GT3R_GLES ON CACHE BOOL "" FORCE)
# SDL's Emscripten port: threads on, no GPU API (the engine uses its OpenGL ES device instead).
set(SDL_PTHREADS ON CACHE BOOL "" FORCE)

function(gt4r_web_targets)
  # SDL's audio output: the engine's cmake/web/sdl_webaudio.c (an AudioWorklet fed by SDL's own audio thread) in place
  # of SDL's ScriptProcessorNode driver.
  if(TARGET SDL3-static)
    get_target_property(_sdl_sources SDL3-static SOURCES)
    list(FILTER _sdl_sources EXCLUDE REGEX "/src/audio/emscripten/SDL_emscriptenaudio\\.c$")
    set_property(TARGET SDL3-static PROPERTY SOURCES ${_sdl_sources} ${GT3R_DIR}/cmake/web/sdl_webaudio.c)
  endif()
  # (the threads' pool: a thread started when no Worker is free waits for the main thread to be free)
  target_link_options(gt4r PRIVATE
    -pthread
    -fwasm-exceptions
    -sPTHREAD_POOL_SIZE=24
    -sALLOW_MEMORY_GROWTH=1
    -sMAXIMUM_MEMORY=4GB
    -sSTACK_SIZE=8MB
    -sFORCE_FILESYSTEM=1
    -sMALLOC=mimalloc
    -sMIN_WEBGL_VERSION=2 -sMAX_WEBGL_VERSION=2 -sGL_ENABLE_GET_PROC_ADDRESS=1
    -lidbfs.js -sEXPORTED_RUNTIME_METHODS=FS,ccall
    --pre-js=${CMAKE_SOURCE_DIR}/cmake/web/browser_pre.js
    --profiling-funcs)
  set_property(TARGET gt4r APPEND PROPERTY LINK_DEPENDS ${CMAKE_SOURCE_DIR}/cmake/web/browser_pre.js)
endfunction()
cmake_language(DEFER CALL gt4r_web_targets)
