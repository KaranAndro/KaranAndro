#pragma once
#include "joystick.h"
#include <QFile>
#ifdef __unix
#include <SDL2/SDL.h>
#else
#include <SDL.h>
#endif

/// @brief SDL Joystick Interface
class JoystickSDL : public Joystick
{
public:
    JoystickSDL(const QString& name, int axisCount, int buttonCount, int hatCount, int index, bool isGameController);

    static QMap<QString, Joystick*> discover();
    static bool init(void);

    int index(void) const { return _index; }
    void setIndex(int index) { _index = index; }

    // This can be uncommented to hide the calibration buttons for gamecontrollers in the future
    // bool requiresCalibration(void) final { return !_isGameController; }

private:
    static void _loadGameControllerMappings();

    bool _open      () final;
    void _close     () final;
    bool _update    () final;

    bool _getButton (int i) final;
    int  _getAxis   (int i) final;
    bool _getHat    (int hat,int i) final;

    SDL_Joystick*       sdlJoystick;
    SDL_GameController* sdlController;

    bool    _isGameController;
    int     _index;      ///< Index for SDL_JoystickOpen

};
