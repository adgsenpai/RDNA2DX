#include "compute.hpp"
#include "display.hpp"
#include <algorithm>
#include <chrono>
#include <cstring>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <memory>
#include <sstream>
#include <stdexcept>

using Clock = std::chrono::steady_clock;
static double seconds(Clock::time_point a, Clock::time_point b) { return std::chrono::duration<double>(b-a).count(); }
struct Preset { const char* name; unsigned w, h, steps; };
static constexpr Preset qualities[] = {{"potato",320,180,32},{"low",640,360,48},{"medium",1280,720,64},{"high",1920,1080,96}};
struct Options {
    std::string demo = "torus", shader, output, metrics, sequence;
    Preset quality = qualities[1];
    unsigned flags = 3, frames = 0, warmup = 0, instructions = 0;
    bool headless = false, benchmark = false, explicitTime = false;
    double time = 0, timestep = 0;
    std::array<float, 2> operands{5.f, 3.f};
};
static unsigned number(const std::string& text, unsigned max) {
    std::size_t used{};
    unsigned long n = std::stoul(text, &used);
    if (used != text.size() || n > max || text[0] == '-') throw std::runtime_error("Invalid integer: " + text);
    return static_cast<unsigned>(n);
}
static double real(const std::string& text) {
    size_t used{};
    double n = std::stod(text,&used);
    if (used != text.size() || !std::isfinite(n)) throw std::runtime_error("Invalid time: " + text);
    return n;
}
static Options parse(int argc, char** argv) {
    Options o;
    unsigned w = 0, h = 0;
    bool warmupGiven = false;
    for (int i = 1; i < argc; ++i) {
        std::string key = argv[i];
        auto value = [&]() -> std::string {
            if (++i >= argc) throw std::runtime_error("Missing value for " + key);
            return argv[i];
        };
        if (key == "--demo") o.demo = value();
        else if (key == "--quality") {
            std::string name = value();
            auto q = std::find_if(std::begin(qualities), std::end(qualities), [&](Preset p){ return p.name == name; });
            if (q == std::end(qualities)) throw std::runtime_error("Unknown quality: " + name);
            o.quality = *q;
        } else if (key == "--headless") o.headless = true;
        else if (key == "--benchmark") o.benchmark = true;
        else if (key == "--shader") o.shader = value();
        else if (key == "--output") o.output = value();
        else if (key == "--sequence-dir") o.sequence = value();
        else if (key == "--metrics") o.metrics = value();
        else if (key == "--time") {o.time = real(value()); o.explicitTime = true;}
        else if (key == "--time-step") o.timestep = real(value());
        else if (key == "--a" || key == "--b") {
            float operand = static_cast<float>(real(value()));
            if (!std::isfinite(operand)) throw std::runtime_error("Operand exceeds FP32 range");
            o.operands[key == "--b"] = operand;
        }
        else if (key == "--instructions") o.instructions = number(value(), 10000000);
        else if (key == "--width") {w = number(value(), 16384); if (!w) throw std::runtime_error("Empty width");}
        else if (key == "--height") {h = number(value(), 16384); if (!h) throw std::runtime_error("Empty height");}
        else if (key == "--frames") {o.frames = number(value(), 1000000); if (!o.frames) throw std::runtime_error("Empty frame count");}
        else if (key == "--warmup") {o.warmup = number(value(), 100000); warmupGiven = true;}
        else if (key == "--no-reflections") o.flags &= ~1u;
        else if (key == "--no-shadows") o.flags &= ~2u;
        else throw std::runtime_error("Unknown option: " + key);
    }
    if (o.demo != "arithmetic" && o.demo != "torus" && o.demo != "sphere" && o.demo != "gradient")
        throw std::runtime_error("Unknown demo: " + o.demo);
    if (o.demo == "arithmetic") {w = h = 1; o.headless = true;}
    if (w) o.quality.w = w;
    if (h) o.quality.h = h;
    if (o.benchmark) {
        o.headless = true;
        if (!o.frames) o.frames = 60;
        if (!warmupGiven) o.warmup = 5;
    }
    if (o.headless && !o.frames) o.frames = 1;
    if (o.shader.empty()) o.shader = "artifacts/dxil/" + o.demo + ".dxil";
    if (o.headless && !o.benchmark && o.demo != "arithmetic" && o.output.empty() && o.sequence.empty() && o.metrics.empty())
        o.output = "artifacts/screenshots/" + o.demo + ".ppm";
    return o;
}
static void ensureParent(const std::string& path) {
    auto parent = std::filesystem::path(path).parent_path();
    if (!parent.empty()) std::filesystem::create_directories(parent);
}
int main(int argc, char** argv) try {
    Options o = parse(argc, argv);
    if (!o.output.empty()) ensureParent(o.output);
    if (!o.sequence.empty()) std::filesystem::create_directories(o.sequence);
    std::ofstream csv;
    if (!o.metrics.empty()) {
        ensureParent(o.metrics);
        csv.open(o.metrics);
        if (!csv) throw std::runtime_error("Cannot open metrics file: " + o.metrics);
        csv << "frame,time_s,gpu_ms,wall_ms\n" << std::fixed << std::setprecision(7);
    }
    Device d;
    unsigned w=o.quality.w, h=o.quality.h, steps=o.quality.steps;
    std::unique_ptr<Display> display;
    if (!o.headless) display = std::make_unique<Display>(d,w,h,o.flags);
    auto compute = std::make_unique<Compute>(d,o.shader,w,h);
    auto frameAt = [&](double time, unsigned flags) {
        Frame frame(w,h,steps,flags,time);
        if (o.demo == "arithmetic") std::memcpy(frame.constants.data()+10, o.operands.data(), sizeof(o.operands));
        return frame;
    };
    for (unsigned i=0; i<o.warmup; ++i) compute->render(frameAt(o.time,o.flags),nullptr,false,false);
    std::cout << "MEASURE_BEGIN" << std::endl;
    auto previous=Clock::now(), refresh=previous;
    unsigned count = 0, sampleFrames = 0;
    double animation = o.time, sumGpu = 0, sumWall = 0, worstWall = 0, sampleWall = 0;
    for (; !o.frames || count < o.frames;) {
        auto start=Clock::now();
        if (display) {
            display->poll();
            if (display->closed) break;
            if (display->requestedQuality) {
                auto p = qualities[display->requestedQuality-1];
                display->requestedQuality=0;
                w=p.w; h=p.h; steps=p.steps;
                display->resize(w,h);
                compute = std::make_unique<Compute>(d,o.shader,w,h);
            }
            if (!display->paused && !o.explicitTime && o.timestep == 0) animation += seconds(previous,start);
            if (display->reset) {animation=0; display->reset=false;}
            if (display->benchmark) {sampleFrames=60; sampleWall=0; display->benchmark=false;}
        }
        previous=start;
        if (!display || o.timestep != 0) animation=o.time+count*o.timestep;
        bool last=o.frames && count+1==o.frames;
        bool screenshot=(last && !o.output.empty()) || (display && display->capture) || !o.sequence.empty();
        Com<ID3D12Resource> buffer;
        if (display) buffer=display->target();
        double gpu=compute->render(frameAt(animation,display?display->flags:o.flags),buffer.Get(),screenshot,o.demo=="arithmetic" && last);
        if (display) display->present();
        auto end=Clock::now();
        double wall=1000*seconds(start,end);
        sumGpu+=gpu; sumWall+=wall; worstWall=std::max(worstWall,wall);
        if (csv.is_open()) csv << count << ',' << animation << ',' << gpu << ',' << wall << '\n';
        if (display && (count==0 || seconds(refresh,end)>=.25)) {
            display->diagnostics(d.name,1000.0/wall,gpu,o.instructions);
            refresh=end;
        }
        if (display && sampleFrames) {
            sampleWall+=wall;
            if (--sampleFrames==0) {
                std::ostringstream summary;
                summary << "RDNA2DX — 60 presented frames, " << std::fixed << std::setprecision(1) << 60000/sampleWall << " FPS";
                SetWindowTextA(display->window,summary.str().c_str());
                std::cout << "interactive_benchmark_fps=" << 60000/sampleWall << std::endl;
            }
        }
        if (last && !o.output.empty()) compute->save(o.output);
        if (!o.sequence.empty()) {
            std::ostringstream path;
            path << o.sequence << "/frame-" << std::setw(4) << std::setfill('0') << count << ".ppm";
            compute->save(path.str());
        }
        if (display && display->capture) {
            std::string path="artifacts/screenshots/capture-"+std::to_string(GetTickCount64())+".ppm";
            ensureParent(path);
            compute->save(path);
            display->capture=false;
        }
        ++count;
    }
    std::cout << "MEASURE_END" << std::endl;
    if (!count) return 0;
    if (csv.is_open()) {csv.close(); if (!csv) throw std::runtime_error("Cannot finish metrics file");}
    std::cout << std::fixed << std::setprecision(7) << "{\"adapter\":" << std::quoted(d.name)
              << ",\"demo\":" << std::quoted(o.demo) << ",\"width\":" << w << ",\"height\":" << h << ",\"frames\":" << count
              << ",\"avg_gpu_ms\":" << sumGpu/count << ",\"avg_fps\":" << 1000*count/sumWall
              << ",\"min_fps\":" << 1000/worstWall;
    if (o.demo=="arithmetic") {
        auto values=compute->arithmeticResult();
        std::cout << std::defaultfloat << std::setprecision(9) << ",\"v0\":" << values[0] << ",\"v3\":" << values[1] << '}' << std::endl;
        float sum = o.operands[0] + o.operands[1];
        return values[0]==sum && values[1]==sum*o.operands[1] ? 0 : 2;
    }
    std::cout << '}' << std::endl;
    return 0;
} catch (const std::exception& error) {
    std::cerr << "RDNA2DX: " << error.what() << std::endl; return 1;
}
