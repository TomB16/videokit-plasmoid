/*
 * ffmpegMon - simple monitor for ffmpeg progress
 *
 * Copyright (C) 2025  Tom Brown
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

#include <QProcess>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QStandardPaths>
#include <QTextStream>
#include <QMap>
#include <QDebug>

#include "ffmpegmon.h"


FFmpegMon::FFmpegMon (QObject *parent)
: QObject(parent)
{
    // No additional initialization needed (m_metadata is default-initialized)
}


int FFmpegMon::getCurrentFrame (void) const
{
    QProcess process;
    QString command = QString("tail -n 16 %1 | grep -oP '^frame=\\K\\d+' | tail -n 1").arg(FFMPEG_PROGRESS_FILE);
    process.start("bash", QStringList() << "-c" << command);
    process.waitForFinished();


    QString output = process.readAllStandardOutput().trimmed();
    int frame = output.toInt();


    return frame;
}


int FFmpegMon::isActive (void)
{
    int isActive = QFile::exists(FFMPEG_PROGRESS_FILE) && QFile::exists(FFMPEG_METADATA_FILE) ? 1 : 0;


    // reload metadata every transition to active

    if (isActive && ! wasActive)
    {
        wasActive = 1;
        loadMetadata ();
    }

    if (wasActive && ! isActive)    wasActive = 0;


    return isActive;
}

int FFmpegMon::transcodeQueueLength (void)
{
    QString path = QDir::homePath () + TRANSCODE_QUEUE;
    QFile file (path);
    int lineCount = -1;
    if (file.open(QIODevice::ReadOnly | QIODevice::Text))
    {
        lineCount = 0;
        QTextStream in (&file);
        while (! in.atEnd ())
        {
            in.readLine ();
            ++lineCount;
        }
        file.close();
    }


    return lineCount;
}

bool FFmpegMon::loadMetadata(const QString& path)
{
    QFile file(path);
    if (!file.exists() || !file.open(QIODevice::ReadOnly | QIODevice::Text))
        return false;

    m_metadata.clear();

    QTextStream in(&file);
    while (!in.atEnd()) {
        QString line = in.readLine().trimmed();
        if (line.isEmpty())
            continue;

        const auto parts = line.split('=', Qt::KeepEmptyParts);
        if (parts.size() != 2)
            continue;

        m_metadata[parts[0].trimmed()] = parts[1].trimmed();

    }

    return !m_metadata.isEmpty();
}


QString FFmpegMon::getNameInput (void) const
{
    // Create a QFileInfo object
    QFileInfo fileInfo (m_metadata.value ("input"));

    // Extract the file name only (without the path)
    QString fileName = fileInfo.fileName();


    return fileName;
}


QString FFmpegMon::getNameOutput (void) const
{
    // Create a QFileInfo object
    QFileInfo fileInfo (m_metadata.value ("output"));

    // Extract the file name only (without the path)
    QString fileName = fileInfo.fileName();


    return fileName;
}


QString FFmpegMon::getValue(const QString& key) const
{
    return m_metadata.value(key, QString());
}


int FFmpegMon::getValueInt(const QString& key) const
{
    bool ok = false;
    int val = m_metadata.value(key).toInt(&ok);
    return ok ? val : -1;
}
