#pragma once

#include <QtCore/qglobal.h>

#if defined(AETHER_UI_STATIC)
#  define AETHER_UI_EXPORT
#elif defined(AETHER_UI_BUILDING_LIB)
#  define AETHER_UI_EXPORT Q_DECL_EXPORT
#else
#  define AETHER_UI_EXPORT Q_DECL_IMPORT
#endif
