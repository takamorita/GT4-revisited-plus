// The engine's platform hooks (platform/hooks.h) and its browser file picker and downloads (platform/ios_files.h) for
// GT4 Revisited in a browser, in place of the engine's platform/web/app_hooks_web.cpp (its own app's).

#ifdef __EMSCRIPTEN__

#include "platform/hooks.h"
#include "platform/ios_files.h"

#include <SDL3/SDL.h>
#include <emscripten.h>

#include <algorithm>
#include <string>
#include <string_view>

namespace {
std::function<void(std::string)> g_web_picked;
} // namespace

extern "C" EMSCRIPTEN_KEEPALIVE void gt3r_web_picked(const char* path) { // (web/start.js)
    auto done = std::move(g_web_picked);
    g_web_picked = nullptr;
    if (done) done(path ? path : "");
}

EM_JS(int, gt4r_web_pick_file, (const char* accept), {
    if (!Module.gt3rPickFile) return 0;
    Module.gt3rPickFile(UTF8ToString(accept));
    return 1;
});

EM_JS(void, gt4r_web_download_later, (const char* path, const char* name), {
    if (Module.gt3rDownloadLater) Module.gt3rDownloadLater(UTF8ToString(path), UTF8ToString(name));
});

namespace gt3r::platform {

void on_start() {
    // SDL's main loop on requestAnimationFrame: the browser's vsync.
    SDL_SetHint(SDL_HINT_MAIN_CALLBACK_RATE, "0");
    emscripten_set_main_loop_timing(EM_TIMING_RAF, 1);
}

void on_quit() {
    EM_ASM({ if (Module.gt3rQuit) Module.gt3rQuit(); });
}

// The browser waits for the GPU between frames, not in the present: the frame's time that was not this iteration's work.
double gpu_wait_ms(double present_ms, double frame_ms, double work_ms) { return std::max(present_ms, frame_ms - work_ms); }

void on_race_start() {}

bool show_document_picker(SDL_Window* window, const SDL_DialogFileFilter* filters, int count,
                          std::function<void(std::string path)> done) {
    (void)window;
    std::string accept;
    for (int i = 0; i < count; ++i) {
        std::string_view pattern = filters[i].pattern ? filters[i].pattern : "";
        while (!pattern.empty()) {
            const size_t end = std::min(pattern.find(';'), pattern.size());
            const std::string_view ext = pattern.substr(0, end);
            if (!ext.empty() && ext != "*") accept += (accept.empty() ? "." : ",.") + std::string(ext);
            pattern.remove_prefix(std::min(end + 1, pattern.size()));
        }
    }
    g_web_picked = std::move(done);
    if (gt4r_web_pick_file(accept.c_str())) return true;
    g_web_picked = nullptr;
    return false;
}

void download_after_write(const std::string& path, const std::string& name) {
    gt4r_web_download_later(path.c_str(), name.c_str());
}

} // namespace gt3r::platform

#endif
