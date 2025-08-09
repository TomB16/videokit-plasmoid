#include "plugin.h"
#include "ffmpegmon.h"
#include <QQmlEngine>

void FFmpegMonPlugin::registerTypes (const char *uri) {
    qmlRegisterType <FFmpegMon> (uri, 1, 0, "FFmpegMon");
}
