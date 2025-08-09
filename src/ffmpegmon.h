




#pragma once

#include <QFile>
#include <QMap>
#include <QString>


#define FFMPEG_METADATA_FILE    "/tmp/ffmpeg.info"
#define FFMPEG_PROGRESS_FILE    "/tmp/ffmpeg.progress"
#define TRANSCODE_QUEUE         "/Transcode/transcode.queue"

class FFmpegMon : public QObject
{
    Q_OBJECT

    public:
        explicit FFmpegMon (QObject *parent = nullptr);

        Q_INVOKABLE bool    loadMetadata(const QString& path = FFMPEG_METADATA_FILE);
        Q_INVOKABLE int     isActive (void);
        Q_INVOKABLE int     getCurrentFrame (void) const;

        Q_INVOKABLE int     transcodeQueueLength (void);


        // Accessors that fetch from the metadata map

        Q_INVOKABLE QString getNameInput(void) const;
        Q_INVOKABLE QString getNameOutput(void) const;

        Q_INVOKABLE QString getValue(const QString& key) const;
        Q_INVOKABLE int     getValueInt(const QString& key) const;


    private:
        QMap<QString, QString> m_metadata;
        int     wasActive = 0;
};

