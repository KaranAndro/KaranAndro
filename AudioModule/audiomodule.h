#ifndef AUDIOMODULE_H
#define AUDIOMODULE_H

#include <QObject>
#include <QQmlProperty>
#include <QQuickItem>
#include <QTimer>
#include <QString>
#include <QTextToSpeech>

class AudioModule : public QObject
{
    Q_OBJECT
    Q_DISABLE_COPY(AudioModule)

    bool m_audioEnabled = false;
    bool m_speakAndDisable = false;
    bool m_alloVoiceFlyView = true;
    bool m_turnOnOff = true;
    bool m_isVoiceSelected = false;

public:
    explicit AudioModule(QObject *parent = nullptr);
    static AudioModule* m_audioModule;
    static AudioModule* getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}
    void enableAudio();
    void disableAudio();
    bool getMillisecondString(const QString& string, QString& match, int& number);
    QString fixTextMessageForAudio(const QString& string);


public slots:
    void speak(QString plainText);
    void speak(QString plainText,bool enableDisable);
    void stop();
    void turnAudioOnOff(bool turnOnOff);
    bool getAudioStatus();
    void setRate(int);
    void setPitch(int);
    void setVolume(int volume);

    void stateChanged(QTextToSpeech::State state);
    void engineSelected(int index);
    bool languageSelected(int language);
    void voiceSelected(int index);

    void localeChanged();  

    void setOnFlyView(bool isOnFlyView);

private:
    QTextToSpeech *m_speech;
    QVector<QVoice> m_voices;
    QVoice currentVoice;
    QStringList engines;
    QVector<QLocale> locales;
    QStringList     _texts;
};
#endif // AUDIOMODULE_H
