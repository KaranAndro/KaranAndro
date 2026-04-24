#ifndef PLATFORMINCLUDES_H
#define PLATFORMINCLUDES_H

#ifdef __android__
#include <qserialport.h>
#include <qserialportinfo.h>
#include <android/log.h>
#include "VideoManager.h"
#endif

#ifdef __Win__
#include <QSerialPort>
#include <QSerialPortInfo>
#define __android_log_print
#endif

#ifdef __Linux__
#include <QSerialPort>
#include <QSerialPortInfo>
#endif

#endif // PLATFORMINCLUDES_H
