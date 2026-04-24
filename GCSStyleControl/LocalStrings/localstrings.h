#ifndef LOCALSTRINGS_H
#define LOCALSTRINGS_H

#include <QObject>
#include <QQmlProperty>
#include <QQuickItem>
#include <qjsonarray.h>
#include <qjsonobject.h>
#include <qjsonvalue.h>
#include <qjsondocument.h>
#include <qfileinfo.h>
#include <qdir.h>

class LocalStrings : public QObject
{
    Q_OBJECT
    Q_DISABLE_COPY(LocalStrings)

private:
    QJsonObject jsonRootObj;
    QJsonObject jsonRootObj1;
    QJsonObject oemString;
    QJsonObject oemString1;
    QJsonArray jsonThemeArray;
    static LocalStrings *m_instance;public:
public:
    explicit LocalStrings(QObject *parent = nullptr);
    int theme = 1;
    Q_INVOKABLE void readLocalStringFile();
    Q_INVOKABLE QString getLocalTextValue(QString textID);
    Q_INVOKABLE void readHellaGCSThemeFile();
    Q_INVOKABLE void setThemeVal(int val);
    Q_INVOKABLE int getThemeVal();

    Q_INVOKABLE QString getThemeData(QString themeName,QString themeID);
    Q_INVOKABLE void setThemeData(QString themeName);
    void updatedOemStrings(QJsonObject oemString);
    static LocalStrings *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE void readLogsStringFile();
    Q_INVOKABLE QString getLocalLogsTextValue(QString logTextID);
    void updatedLogsOemStrings(QJsonObject m_oemString);
signals:

};

#endif // LOCALSTRINGS_H
