#include <QRegularExpression>
#include "audiomodule.h"
#include "mainwindowglobalcontext.h"
#include <QSettings>
AudioModule *AudioModule::m_audioModule = nullptr;

AudioModule::AudioModule(QObject *parent)
    : QObject(parent),
      m_speech(nullptr)
{
    m_speech = new QTextToSpeech(this);
    connect(m_speech, &QTextToSpeech::stateChanged, this, &AudioModule::stateChanged);
    QSettings settings;
    settings.beginGroup("AudioModule");
     m_turnOnOff = true;//settings.value("isEnabled", true).toBool();
    if(m_turnOnOff)
    {
        m_audioEnabled = true;
        m_isVoiceSelected = true;
    }
    else
    {
        m_audioEnabled = false;
        m_isVoiceSelected = false;
    }
    settings.endGroup();
}

void AudioModule::turnAudioOnOff(bool turnOnOff)
{
    m_turnOnOff = turnOnOff;
    QSettings settings;
    settings.beginGroup("AudioModule");
    settings.setValue("isEnabled", m_turnOnOff);
    settings.endGroup();
    if(m_turnOnOff)
    {
        m_audioEnabled = true;
        m_isVoiceSelected = true;
    }
    else
    {
        m_audioEnabled = false;
        m_isVoiceSelected = false;
    }

}

bool AudioModule::getAudioStatus()
{
    return m_turnOnOff;
}

void AudioModule::enableAudio()
{
    m_speakAndDisable = false;
    m_audioEnabled = true;
}

void AudioModule::disableAudio()
{
    m_audioEnabled = false;
}

void AudioModule::speak(QString plainText,bool enableDisable)
{
    if(VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("quadPlane") ||  VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("plane")){
        plainText = plainText.toLower();
        if (plainText.startsWith("q"))
            plainText.replace("q", "Q ");  // Replace the lowercase 'q' with uppercase 'Q' for VTOL modes
    }
    else{
        if(plainText == "RTL")
            plainText = "R T L";
    }
    if(m_isVoiceSelected)
    {
        if(enableDisable)
        {
            enableAudio();
        }
        else
        {
            m_speech->stop();
            m_speakAndDisable = true;
            _texts.clear();
        }

        if(m_audioEnabled && m_turnOnOff)
        {
            if(m_speech->state() == QTextToSpeech::Speaking) {
                if(!_texts.contains(plainText)) {
                    if(_texts.size() > 5) {
                        _texts.removeFirst();
                    }
                    _texts.append(plainText);
                }
            } else {
                m_speech->say(plainText);
            }
        }
    }
}

void AudioModule::speak(QString plainText)
{
    if(m_audioEnabled && m_alloVoiceFlyView && m_turnOnOff && m_isVoiceSelected)
    {
       // qDebug()<<"Speaking " << plainText;
        if(m_speech->state() == QTextToSpeech::Speaking) {
            if(!_texts.contains(plainText)) {
                if(_texts.size() > 5) {
                    _texts.removeFirst();
                }
                _texts.append(plainText);
            }
        } else {
            m_speech->say(plainText);
        }
    }
}

void AudioModule::setOnFlyView(bool isOnFlyView)
{
}

void AudioModule::stop()
{
    m_speech->stop();
}

void AudioModule::setRate(int rate)
{
    m_speech->setRate(rate / 10.0);
}

void AudioModule::setPitch(int pitch)
{
    m_speech->setPitch(pitch / 10.0);
}

void AudioModule::setVolume(int volume)
{
    m_speech->setVolume(volume / 100.0);
}

void AudioModule::stateChanged(QTextToSpeech::State state)
{
    if (state == QTextToSpeech::Speaking) {
        //qDebug() << "Speech started...";
    } else if (state == QTextToSpeech::Ready)
    {
        if(_texts.size()) {
            QString text = _texts.first();
            _texts.removeFirst();
            speak(text);
        }
        if(m_speakAndDisable == true)
        {
            disableAudio();
            m_speakAndDisable = false;
        }
    }
//    else if (state == QTextToSpeech::Paused)
//        //qDebug() << "Speech paused...";
//    else
//        qDebug() << "Speech error!";

}

void AudioModule::engineSelected(int index)
{
    QString engineName = engines.at(index);
    delete m_speech;
    if (engineName == "default")
        m_speech = new QTextToSpeech(this);
    else
        m_speech = new QTextToSpeech(engineName, this);
    // Populate the languages combobox before connecting its signal.
    locales = m_speech->availableLocales();
    QLocale current = m_speech->locale();
    for (const QLocale &locale : locales) {
        QString name(QString("locales >> %1 (%2)")
                     .arg(QLocale::languageToString(locale.language()))
                     .arg(QLocale::countryToString(locale.country())));
        QVariant localeVariant(locale);
        if (locale.name() == current.name())
            current = locale;
    }

    connect(m_speech, &QTextToSpeech::stateChanged, this, &AudioModule::stateChanged);
    connect(m_speech, &QTextToSpeech::localeChanged, this, &AudioModule::localeChanged);

    localeChanged();
    if(languageSelected(0))
    {
        voiceSelected(0);
        setRate(0);
        setPitch(0);
        setVolume(100);
    }

}

bool AudioModule::languageSelected(int language)
{
    if(locales.count() > language)
    {
        QLocale locale = locales.at(language);
        m_speech->setLocale(locale);
        m_isVoiceSelected = true;
        return true;
    }
    return false;
}

void AudioModule::voiceSelected(int index)
{
    if(m_voices.count() > index)
        m_speech->setVoice(m_voices.at(index));
}


void AudioModule::localeChanged()
{
    m_voices = m_speech->availableVoices();
    QVoice currentVoice = m_speech->voice();
    for (const QVoice &voice : qAsConst(m_voices)) {

    }

}


AudioModule* AudioModule::getInstance()
{
    if (AudioModule::m_audioModule == nullptr)
    {
        AudioModule::m_audioModule = new AudioModule(nullptr);
    }
    return AudioModule::m_audioModule;
}

bool AudioModule::getMillisecondString(const QString& string, QString& match, int& number) {
    static QRegularExpression re("([0-9]+ms)");
    QRegularExpressionMatchIterator i = re.globalMatch(string);
    while (i.hasNext()) {
        QRegularExpressionMatch qmatch = i.next();
        if (qmatch.hasMatch()) {
            match = qmatch.captured(0);
            number = qmatch.captured(0).replace("ms", "").toInt();
            return true;
        }
    }
    return false;
}

QString AudioModule::fixTextMessageForAudio(const QString& string) {
    QString match;
    QString newNumber;
    QString result = string;

    //-- Look for codified terms
    if(result.contains("ERR ", Qt::CaseInsensitive)) {
        result.replace("ERR ", "error ", Qt::CaseInsensitive);
    }
    if(result.contains("ERR:", Qt::CaseInsensitive)) {
        result.replace("ERR:", "error.", Qt::CaseInsensitive);
    }
    if(result.contains("POSCTL", Qt::CaseInsensitive)) {
        result.replace("POSCTL", "Position Control", Qt::CaseInsensitive);
    }
    if(result.contains("ALTCTL", Qt::CaseInsensitive)) {
        result.replace("ALTCTL", "Altitude Control", Qt::CaseInsensitive);
    }
    if(result.contains("AUTO_RTL", Qt::CaseInsensitive)) {
        result.replace("AUTO_RTL", "auto Return To Launch", Qt::CaseInsensitive);
    } else if(result.contains("RTL", Qt::CaseInsensitive)) {
        result.replace("RTL", "Return To Launch", Qt::CaseInsensitive);
    }
    if(result.contains("ACCEL ", Qt::CaseInsensitive)) {
        result.replace("ACCEL ", "accelerometer ", Qt::CaseInsensitive);
    }
    if(result.contains("RC_MAP_MODE_SW", Qt::CaseInsensitive)) {
        result.replace("RC_MAP_MODE_SW", "RC mode switch", Qt::CaseInsensitive);
    }
    if(result.contains("REJ.", Qt::CaseInsensitive)) {
        result.replace("REJ.", "Rejected", Qt::CaseInsensitive);
    }
    if(result.contains("WP", Qt::CaseInsensitive)) {
        result.replace("WP", "way point", Qt::CaseInsensitive);
    }
    if(result.contains("CMD", Qt::CaseInsensitive)) {
        result.replace("CMD", "command", Qt::CaseInsensitive);
    }
    if(result.contains("COMPID", Qt::CaseInsensitive)) {
        result.replace("COMPID", "component eye dee", Qt::CaseInsensitive);
    }
    if(result.contains(" params ", Qt::CaseInsensitive)) {
        result.replace(" params ", " parameters ", Qt::CaseInsensitive);
    }
    if(result.contains(" id ", Qt::CaseInsensitive)) {
        result.replace(" id ", " eye dee ", Qt::CaseInsensitive);
    }
    if(result.contains(" ADSB ", Qt::CaseInsensitive)) {
        result.replace(" ADSB ", " Hey Dee Ess Bee ", Qt::CaseInsensitive);
    }
    if(result.contains(" EKF ", Qt::CaseInsensitive)) {
        result.replace(" EKF ", " Eee Kay Eff ", Qt::CaseInsensitive);
    }
    if(result.contains("PREARM", Qt::CaseInsensitive)) {
        result.replace("PREARM", "pre arm", Qt::CaseInsensitive);
    }
    if(result.contains("PITOT", Qt::CaseInsensitive)) {
        result.replace("PITOT", "pee toe", Qt::CaseInsensitive);
    }

    // Convert negative numbers
    QRegularExpression re(QStringLiteral("(-)[0-9]*\\.?[0-9]"));
    QRegularExpressionMatch reMatch = re.match(result);
    while (reMatch.hasMatch()) {
        if (!reMatch.captured(1).isNull()) {
            // There is a negative prefix
            result.replace(reMatch.capturedStart(1), reMatch.capturedEnd(1) - reMatch.capturedStart(1), tr(" negative "));
        }
        reMatch = re.match(result);
    }

    // Convert real number with decimal point
    re.setPattern(QStringLiteral("([0-9]+)(\\.)([0-9]+)"));
    reMatch = re.match(result);
    while (reMatch.hasMatch()) {
        if (!reMatch.captured(2).isNull()) {
            // There is a decimal point
            result.replace(reMatch.capturedStart(2), reMatch.capturedEnd(2) - reMatch.capturedStart(2), tr(" point "));
        }
        reMatch = re.match(result);
    }

    // Convert meter postfix after real number
    re.setPattern(QStringLiteral("[0-9]*\\.?[0-9]\\s?(m)([^A-Za-z]|$)"));
    reMatch = re.match(result);
    while (reMatch.hasMatch()) {
        if (!reMatch.captured(1).isNull()) {
            // There is a meter postfix
            result.replace(reMatch.capturedStart(1), reMatch.capturedEnd(1) - reMatch.capturedStart(1), tr(" meters"));
        }
        reMatch = re.match(result);
    }

    int number;
    if(getMillisecondString(string, match, number) && number > 1000) {
        if(number < 60000) {
            int seconds = number / 1000;
            newNumber = QString("%1 second%2").arg(seconds).arg(seconds > 1 ? "s" : "");
        } else {
            int minutes = number / 60000;
            int seconds = (number - (minutes * 60000)) / 1000;
            if (!seconds) {
                newNumber = QString("%1 minute%2").arg(minutes).arg(minutes > 1 ? "s" : "");
            } else {
                newNumber = QString("%1 minute%2 and %3 second%4").arg(minutes).arg(minutes > 1 ? "s" : "").arg(seconds).arg(seconds > 1 ? "s" : "");
            }
        }
        result.replace(match, newNumber);
    }
    return result;
}
