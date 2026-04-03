#include "joystickmanager.h"
#include "VehicleManager/CommLink/myserialport.h"
#include <QDebug>
#include <QSettings>
#ifdef __android__
#include "Joystick/joystickandroid.h"
#else
    #include "JoystickSDL.h"
    #define __sdljoystick__
#endif

const char * JoystickManager::_settingsGroup =              "JoystickManager";
const char * JoystickManager::_settingsKeyActiveJoystick =  "ActiveJoystick";

JoystickManager::JoystickManager(QObject *parent)
    : QObject(parent)
    , _activeJoystick(nullptr)
{
    init();
}

JoystickManager::~JoystickManager() {
//    QMap<QString, Joystick*>::iterator i;
//    for (i = _name2JoystickMap.begin(); i != _name2JoystickMap.end(); ++i) {
//        qDebug() << "Releasing joystick:" << i.key();
//        delete i.value();
//    }
//    qDebug() << "Done";
}

void JoystickManager::init() {
#ifdef __sdljoystick__
    if (!JoystickSDL::init()) {
        return;
    }
    _setActiveJoystickFromSettings();
#elif defined(__android__)
    if (!JoystickAndroid::init(this)) {
        return;
    }
    connect(this, &JoystickManager::updateAvailableJoysticksSignal, this, &JoystickManager::restartJoystickCheckTimer);
#endif
    connect(&_joystickCheckTimer, &QTimer::timeout, this, &JoystickManager::_updateAvailableJoysticks);
    _joystickCheckTimerCounter = 5;
    _joystickCheckTimer.start(1000);
}

void JoystickManager::_setActiveJoystickFromSettings(void)
{
    QMap<QString,Joystick*> newMap;

#ifdef __sdljoystick__
    // Get the latest joystick mapping
    newMap = JoystickSDL::discover();
#elif defined(__android__)
    newMap = JoystickAndroid::discover();
#endif

    if (_activeJoystick && !newMap.contains(_activeJoystick->name())) {
        qDebug() << "Active joystick removed";
        setActiveJoystick(nullptr);
    }

    // Check to see if our current mapping contains any joysticks that are not in the new mapping
    // If so, those joysticks have been unplugged, and need to be cleaned up
    QMap<QString, Joystick*>::iterator i;
    for (i = _name2JoystickMap.begin(); i != _name2JoystickMap.end(); ++i) {
        if (!newMap.contains(i.key())) {
            qDebug() << "Releasing joystick:" << i.key();
            i.value()->wait(1000);
            i.value()->deleteLater();
        }
    }

    _name2JoystickMap = newMap;
    emit availableJoysticksChanged();

    if (!_name2JoystickMap.count()) {
        setActiveJoystick(nullptr);
        return;
    }

    QSettings settings;

    settings.beginGroup(_settingsGroup);
    QString name = settings.value(_settingsKeyActiveJoystick).toString();

    if (name.isEmpty()) {
        name = _name2JoystickMap.first()->name();
    }

    setActiveJoystick(_name2JoystickMap.value(name, _name2JoystickMap.first()));
    settings.setValue(_settingsKeyActiveJoystick, _activeJoystick->name());
}

Joystick* JoystickManager::activeJoystick(void)
{
    qDebug() << "returning active joystick"<<_activeJoystick;
    return _activeJoystick;
}

void JoystickManager::setActiveJoystick(Joystick* joystick)
{
    QSettings settings;

    if (joystick != nullptr && !_name2JoystickMap.contains(joystick->name())) {
        qWarning() << "Set active not in map" << joystick->name();
        return;
    }

    if (_activeJoystick == joystick) {
        return;
    }

    if (_activeJoystick) {
        disconnect(_activeJoystick,&Joystick::sendRcChannelRaw,MySerialPort::getInstance(),&MySerialPort::setRCrawChn);
        _activeJoystick->stopPolling();
    }

    _activeJoystick = joystick;

    if (_activeJoystick != nullptr) {
        qDebug() << "Set active:" << _activeJoystick->name();
        if(!_activeJoystick->isRunning())
        {
            connect(_activeJoystick,&Joystick::sendRcChannelRaw,MySerialPort::getInstance(),&MySerialPort::setRCrawChn,Qt::UniqueConnection);
            _activeJoystick->start();
        }
        settings.beginGroup(_settingsGroup);
        settings.setValue(_settingsKeyActiveJoystick, _activeJoystick->name());
    }


     if (_activeJoystick)
     {
        _activeJoystick->_loadSettings();
        QStringList buttonActions = _activeJoystick->buttonActions();
        if (_activeJoystick->joystickEnabled()) {
            joystick->startPolling();
        } else {
            joystick->stopPolling();
            joystick->wait(500);
        }
     }
    emit activeJoystickChanged(_activeJoystick);
    emit activeJoystickNameChanged(_activeJoystick?_activeJoystick->name():"");
}

QVariantList JoystickManager::joysticks(void)
{
    QVariantList list;

    for (const QString &name: _name2JoystickMap.keys()) {
        list += QVariant::fromValue(_name2JoystickMap[name]);
    }

    qDebug() << "joysticks list :" << list.count();

    return list;
}

QStringList JoystickManager::joystickNames(void)
{
    return _name2JoystickMap.keys();
}

QString JoystickManager::activeJoystickName(void)
{
    return _activeJoystick ? _activeJoystick->name() : QString();
}

void JoystickManager::setActiveJoystickName(const QString& name)
{
    if (!_name2JoystickMap.contains(name)) {
        qWarning() << "Set active not in map" << name;
        return;
    }

    setActiveJoystick(_name2JoystickMap[name]);
}

void JoystickManager::_updateAvailableJoysticks()
{
#ifdef __sdljoystick__
    SDL_Event event;
    while (SDL_PollEvent(&event)) {
        switch(event.type) {
        case SDL_QUIT:
            qDebug() << "SDL ERROR:" << SDL_GetError();
            break;
        case SDL_JOYDEVICEADDED:
            qDebug() << "Joystick added:" << event.jdevice.which;
            _setActiveJoystickFromSettings();
            break;
        case SDL_JOYDEVICEREMOVED:
            qDebug() << "Joystick removed:" << event.jdevice.which;
            _setActiveJoystickFromSettings();
            break;
        default:
            break;
        }
    }
#elif defined(__android__)
    _joystickCheckTimerCounter--;
    _setActiveJoystickFromSettings();
    if (_joystickCheckTimerCounter <= 0) {
        _joystickCheckTimer.stop();
    }
#endif
}

void JoystickManager::restartJoystickCheckTimer()
{
    _joystickCheckTimerCounter = 5;
    _joystickCheckTimer.start(1000);
}

void JoystickManager::setActionToButton(int button, const QString& action)
{
   if(_activeJoystick)
     _activeJoystick->setButtonAction(button, action);
}

QStringList JoystickManager::getActionsList()
{
    if(_activeJoystick)
        return _activeJoystick->buttonActions();
    QStringList list;
    return list;
}
