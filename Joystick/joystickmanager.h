#ifndef JOYSTICKMANAGER_H
#define JOYSTICKMANAGER_H

#include <QObject>
#include <QVariantList>
#include <Joystick/joystick.h>
#include <QTimer>

class JoystickManager : public QObject
{
    Q_OBJECT
public:
    explicit JoystickManager(QObject *parent = nullptr);
    ~JoystickManager();

    /// List of available joysticks
    Q_PROPERTY(QVariantList joysticks READ joysticks NOTIFY availableJoysticksChanged)
    Q_PROPERTY(QStringList  joystickNames READ joystickNames NOTIFY availableJoysticksChanged)

    /// Active joystick
    Q_PROPERTY(Joystick* activeJoystick READ activeJoystick WRITE setActiveJoystick NOTIFY activeJoystickChanged)
    Q_PROPERTY(QString activeJoystickName READ activeJoystickName WRITE setActiveJoystickName NOTIFY activeJoystickNameChanged)

    QVariantList joysticks();
    QStringList joystickNames(void);

    Joystick* activeJoystick(void);
    void setActiveJoystick(Joystick* joystick);

    QString activeJoystickName(void);
    void setActiveJoystickName(const QString& name);

    void restartJoystickCheckTimer(void);

public slots:
    Q_INVOKABLE void init();
    Q_INVOKABLE void setActionToButton(int button, const QString& action);
    Q_INVOKABLE QStringList getActionsList();

signals:
    void activeJoystickChanged(Joystick* joystick);
    void activeJoystickNameChanged(const QString& name);
    void availableJoysticksChanged(void);
    void updateAvailableJoysticksSignal();

private slots:
    void _updateAvailableJoysticks(void);

private:
    void _setActiveJoystickFromSettings(void);

private:
    Joystick*                   _activeJoystick;
    QMap<QString, Joystick*>    _name2JoystickMap;

    static const char * _settingsGroup;
    static const char * _settingsKeyActiveJoystick;

    int _joystickCheckTimerCounter;
    QTimer _joystickCheckTimer;
};

#endif // JOYSTICKMANAGER_H
