#include "ColorPalette.h"
#include "Enums.h"
#include "PaletteEngine.h"
#include "SpringSolver.h"

#include <QtCore/QCoreApplication>
#include <QtCore/QString>
#include <QtGui/QColor>

#include <algorithm>
#include <array>
#include <chrono>
#include <cstdio>
#include <numeric>
#include <vector>

using namespace aether;

namespace {

volatile double g_sinkDouble = 0.0;
volatile int g_sinkInt = 0;

struct BenchStats {
    double avgUs = 0.0;
    double medianUs = 0.0;
    double p95Us = 0.0;
    double maxUs = 0.0;
};

BenchStats computeStats(std::vector<double>& samplesUs)
{
    std::sort(samplesUs.begin(), samplesUs.end());
    BenchStats st;
    if (samplesUs.empty()) {
        return st;
    }
    const double sum = std::accumulate(samplesUs.begin(), samplesUs.end(), 0.0);
    st.avgUs = sum / static_cast<double>(samplesUs.size());
    st.medianUs = samplesUs[samplesUs.size() / 2];
    const size_t p95Idx = std::min<size_t>(
        samplesUs.size() - 1,
        static_cast<size_t>(static_cast<double>(samplesUs.size()) * 0.95));
    st.p95Us = samplesUs[p95Idx];
    st.maxUs = samplesUs.back();
    return st;
}

} // namespace

int main(int argc, char* argv[])
{
    QCoreApplication app(argc, argv);

    // 1. Benchmark PaletteEngine::populate (21 seeds x 2 modes x 3 contrasts x 5 rounds = 630 rebuilds)
    const std::array<QColor, 21> seeds = {
        QColor("#2563EB"), QColor("#000000"), QColor("#FFFFFF"), QColor("#FFFF00"),
        QColor("#808080"), QColor("#0F766E"), QColor("#7C3AED"), QColor("#DC2626"),
        QColor("#D97706"), QColor("#059669"), QColor("#EC4899"), QColor("#06B6D4"),
        QColor("#F97316"), QColor("#84CC16"), QColor("#6366F1"), QColor("#14B8A6"),
        QColor("#F43F5E"), QColor("#1E293B"), QColor("#F8FAFC"), QColor("#3B82F6"),
        QColor("#A855F7")
    };
    const std::array<double, 3> contrasts = { 0.0, 0.5, 1.0 };
    const std::array<bool, 2> modes = { false, true };

    ColorPalette palette;
    // Warmup
    for (int w = 0; w < 20; ++w) {
        PaletteEngine::populate(palette, seeds[static_cast<size_t>(w) % seeds.size()],
                                (w % 2) != 0, SchemeVariant::TonalSpot, 0.0);
    }

    std::vector<double> populateSamplesUs;
    populateSamplesUs.reserve(seeds.size() * modes.size() * contrasts.size() * 5);

    for (int round = 0; round < 5; ++round) {
        for (const QColor& seed : seeds) {
            for (bool isDark : modes) {
                for (double contrast : contrasts) {
                    const auto t0 = std::chrono::steady_clock::now();
                    PaletteEngine::populate(palette, seed, isDark, SchemeVariant::TonalSpot, contrast);
                    const auto t1 = std::chrono::steady_clock::now();
                    const double us = std::chrono::duration<double, std::micro>(t1 - t0).count();
                    populateSamplesUs.push_back(us);
                    g_sinkInt = g_sinkInt + palette.primary().red();
                }
            }
        }
    }

    const BenchStats popSt = computeStats(populateSamplesUs);
    const double rebuildsPerSec = popSt.avgUs > 0.0 ? (1e6 / popSt.avgUs) : 0.0;
    std::printf(
        "BENCH_RESULT name=PaletteEngine_populate count=%zu avg_ms=%.4f median_ms=%.4f p95_ms=%.4f max_ms=%.4f rebuilds_per_sec=%.1f\n",
        populateSamplesUs.size(),
        popSt.avgUs / 1000.0,
        popSt.medianUs / 1000.0,
        popSt.p95Us / 1000.0,
        popSt.maxUs / 1000.0,
        rebuildsPerSec);

    // 2. Benchmark SpringSolver::step (1,000,000 steps across 3 presets)
    SpringSolver solver;
    const std::array<std::pair<double, double>, 3> springPresets = {
        std::pair{ 0.22, 0.12 },
        std::pair{ 0.32, 0.0 },
        std::pair{ 0.28, -0.25 }
    };
    solver.setSwiftUISpring(springPresets[0].first, springPresets[0].second);
    solver.snapTo(0.0);
    solver.setTarget(100.0);
    for (int w = 0; w < 1000; ++w) {
        solver.step(1.0 / 60.0);
    }

    constexpr int kSpringSteps = 1000000;
    const auto s0 = std::chrono::steady_clock::now();
    for (int i = 0; i < kSpringSteps; ++i) {
        if ((i & 63) == 0) {
            const auto& preset = springPresets[static_cast<size_t>((i >> 6) % 3)];
            solver.setSwiftUISpring(preset.first, preset.second);
            solver.setTarget(((i >> 6) & 1) ? 120.0 : 0.0);
        }
        solver.step(1.0 / 120.0);
    }
    const auto s1 = std::chrono::steady_clock::now();
    g_sinkDouble = solver.value() + solver.velocity();
    const double springTotalNs = std::chrono::duration<double, std::nano>(s1 - s0).count();
    const double springNsPerStep = springTotalNs / static_cast<double>(kSpringSteps);
    const double springMStepsPerSec = 1000.0 / springNsPerStep;
    std::printf(
        "BENCH_RESULT name=SpringSolver_step steps=%d total_ms=%.2f ns_per_step=%.2f M_steps_per_sec=%.2f\n",
        kSpringSteps,
        springTotalNs / 1e6,
        springNsPerStep,
        springMStepsPerSec);

    // 3. Benchmark PaletteEngine::contrastRatio (1,000,000 ops)
    const std::array<std::pair<QColor, QColor>, 4> pairs = {
        std::pair{ palette.onSurface(), palette.surface() },
        std::pair{ palette.onPrimary(), palette.primary() },
        std::pair{ palette.onWarningContainer(), palette.warningContainer() },
        std::pair{ palette.onDangerContainer(), palette.dangerContainer() }
    };
    constexpr int kContrastOps = 1000000;
    double contrastAcc = 0.0;
    const auto c0 = std::chrono::steady_clock::now();
    for (int i = 0; i < kContrastOps; ++i) {
        const auto& p = pairs[static_cast<size_t>(i) & 3U];
        contrastAcc += PaletteEngine::contrastRatio(p.first, p.second);
    }
    const auto c1 = std::chrono::steady_clock::now();
    g_sinkDouble = g_sinkDouble + contrastAcc;
    const double contrastTotalNs = std::chrono::duration<double, std::nano>(c1 - c0).count();
    const double contrastNsPerOp = contrastTotalNs / static_cast<double>(kContrastOps);
    std::printf(
        "BENCH_RESULT name=PaletteEngine_contrastRatio ops=%d total_ms=%.2f ns_per_op=%.2f M_ops_per_sec=%.2f\n",
        kContrastOps,
        contrastTotalNs / 1e6,
        contrastNsPerOp,
        1000.0 / contrastNsPerOp);

    // 4. Benchmark Icon lookup (enum + string)
    constexpr int kEnumIconOps = 1000000;
    const std::array<int, 8> iconCodes = {
        IconName::Home, IconName::Settings, IconName::Search, IconName::CheckCircle,
        IconName::Warning, IconName::Delete, IconName::Dashboard, IconName::Palette
    };
    int iconLenSum = 0;
    const auto i0 = std::chrono::steady_clock::now();
    for (int i = 0; i < kEnumIconOps; ++i) {
        iconLenSum += iconGlyphFromCode(iconCodes[static_cast<size_t>(i) & 7U]).size();
    }
    const auto i1 = std::chrono::steady_clock::now();
    const double enumNs = std::chrono::duration<double, std::nano>(i1 - i0).count() / static_cast<double>(kEnumIconOps);

    constexpr int kNameIconOps = 200000;
    const std::array<QString, 8> iconNames = {
        QStringLiteral("home"), QStringLiteral("settings"), QStringLiteral("search"), QStringLiteral("check_circle"),
        QStringLiteral("warning"), QStringLiteral("delete"), QStringLiteral("dashboard"), QStringLiteral("palette")
    };
    const auto n0 = std::chrono::steady_clock::now();
    for (int i = 0; i < kNameIconOps; ++i) {
        iconLenSum += iconGlyphFromName(iconNames[static_cast<size_t>(i) & 7U]).size();
    }
    const auto n1 = std::chrono::steady_clock::now();
    const double nameNs = std::chrono::duration<double, std::nano>(n1 - n0).count() / static_cast<double>(kNameIconOps);
    g_sinkInt = g_sinkInt + iconLenSum;

    std::printf(
        "BENCH_RESULT name=IconLookup enum_ops=%d enum_ns_per_op=%.2f name_ops=%d name_ns_per_op=%.2f\n",
        kEnumIconOps, enumNs, kNameIconOps, nameNs);

    std::fflush(stdout);
    return 0;
}
