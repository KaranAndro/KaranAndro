#ifndef SPLASHSCREEN_H
#define SPLASHSCREEN_H
#include <QSplashScreen>

class SplashScreen
{
    int m_width;
    int m_height;
    float m_aspect;
    QSplashScreen *splashBackground;
    QSplashScreen *splash;
    QPixmap *pixmap;

    QString m_logo1Path;
    QString m_logo2Path;
    QString m_text1;
    QString m_text2;

public:
    SplashScreen(QPixmap *p,int w,int h,QString logo1,QString logo2,QString text1,QString text2);
    void show();
    void close();
    void renderSplash();
};

#endif // SPLASHSCREEN_H
