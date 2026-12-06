add_library(aether_mcu STATIC
    cpp/blend/blend.cc
    cpp/cam/cam.cc
    cpp/cam/hct.cc
    cpp/cam/hct_solver.cc
    cpp/cam/viewing_conditions.cc
    cpp/contrast/contrast.cc
    cpp/dislike/dislike.cc
    cpp/dynamiccolor/dynamic_color.cc
    cpp/dynamiccolor/dynamic_scheme.cc
    cpp/dynamiccolor/material_dynamic_colors.cc
    cpp/palettes/tones.cc
    cpp/quantize/lab.cc
    cpp/scheme/scheme_content.cc
    cpp/scheme/scheme_expressive.cc
    cpp/scheme/scheme_fidelity.cc
    cpp/scheme/scheme_fruit_salad.cc
    cpp/scheme/scheme_monochrome.cc
    cpp/scheme/scheme_neutral.cc
    cpp/scheme/scheme_rainbow.cc
    cpp/scheme/scheme_tonal_spot.cc
    cpp/scheme/scheme_vibrant.cc
    cpp/temperature/temperature_cache.cc
    cpp/utils/utils.cc
)

target_compile_features(aether_mcu PUBLIC cxx_std_17)

set_target_properties(aether_mcu PROPERTIES
    POSITION_INDEPENDENT_CODE ON
)

if(MSVC)
    target_compile_options(aether_mcu PRIVATE /utf-8 /w)
else()
    target_compile_options(aether_mcu PRIVATE -w)
endif()

target_include_directories(aether_mcu PUBLIC
    "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>"
)
