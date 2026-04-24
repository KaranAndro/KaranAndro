#include "splashscreen.h"
#include "mainwindowglobalcontext.h"

// pass empty string to hide components
SplashScreen::SplashScreen(QPixmap* p,int w, int h, QString logo1, QString logo2, QString text1, QString text2):
    m_width(w),
    m_height(h),
    pixmap(p),
    m_logo1Path(logo1),
    m_logo2Path(logo2),
    m_text1(text1),
    m_text2(text2)
{
    m_aspect = m_width/m_height;
    renderSplash();
}

void SplashScreen::renderSplash()
{
    QPixmap pixRect(m_width,m_height);

    QPixmap pixmapForSplash =  *pixmap;


    pixRect.scaled(m_width, m_width,Qt::IgnoreAspectRatio,Qt::SmoothTransformation);
    QPainter painterBG(&pixRect);
    QPainter paitnterImage(&pixmapForSplash);
    paitnterImage.setRenderHint(QPainter::Antialiasing,true);
    paitnterImage.setRenderHint(QPainter::SmoothPixmapTransform,true);
    paitnterImage.setRenderHint(QPainter::HighQualityAntialiasing,true);

    painterBG.setRenderHint(QPainter::Antialiasing,true);
    painterBG.setRenderHint(QPainter::SmoothPixmapTransform,true);
    painterBG.setRenderHint(QPainter::HighQualityAntialiasing,true);

    QRect r= pixRect.rect();
    painterBG.setBrush(QBrush(QColor(StyleGlobalConsts::getInstance()->getFlightLogsHeaderTextColor()))); // Qt::grey
    painterBG.fillRect(r, painterBG.brush());

    if(m_logo1Path != "")
    {
        QPixmap pixmapLogo(m_logo1Path);
        pixmapLogo = pixmapLogo.scaled((pixmapForSplash.width()*0.15),(pixmapForSplash.height()*0.15),Qt::KeepAspectRatio,Qt::SmoothTransformation);
        paitnterImage.drawPixmap(pixmapForSplash.width()*0.25, pixmapForSplash.height()*0.04,pixmapLogo);
    }
    if(m_logo2Path != "")
    {
        QPixmap pixmapLogo(m_logo2Path);
        pixmapLogo = pixmapLogo.scaled((pixmapForSplash.width()*0.15),(pixmapForSplash.height()*0.15),Qt::KeepAspectRatio,Qt::SmoothTransformation);
        paitnterImage.drawPixmap(pixmapForSplash.width()*0.08, pixmapForSplash.height()*0.05,pixmapLogo);
    }

    int rect1X = (int)pixmapForSplash.width()*0.07;
    int rect1Y = (int)pixmapForSplash.height()*0.92;
    int rect1W = (int)pixmapForSplash.width()/2;
    int rect1H = (int)pixmapForSplash.height()*0.1;

    int rect2X = (int)pixmapForSplash.width() *0.023;
    int rect2Y = (int)pixmapForSplash.height()*0.916;
    int rect2W = (int)pixmapForSplash.width()/2;
    int rect2H = (int)pixmapForSplash.height()*0.1;

    //adjust text1 , text2 position and dimentions
    const QRect rectText1 = QRect(rect1X,rect1Y, rect1W, rect1H);
    const QRect rectText2 = QRect(rect2X,rect2Y, rect2W, rect2H);

    if(m_text1 != "")
    {
            QFont font = paitnterImage.font();
            font.setPixelSize(130);
            paitnterImage.setFont(font);
            paitnterImage.setPen(QColor("#56665B"));
            paitnterImage.drawText(rectText1, 0, m_text1);

    }
    if(m_text2 != "")
    {

            QFont font = paitnterImage.font();
            font.setPixelSize(150);
            paitnterImage.setFont(font);
            paitnterImage.setPen(QColor("#56665B"));
            paitnterImage.drawText(rectText2, 0, m_text2);
    }
    paitnterImage.end();

    splashBackground = new QSplashScreen(pixRect, Qt::WindowStaysOnTopHint);
    splashBackground->setEnabled(false); //Prevent user from closing the splash
    splashBackground->show();

    splash = new QSplashScreen(pixmapForSplash.scaled(m_width, m_height,Qt::KeepAspectRatio,Qt::SmoothTransformation), Qt::WindowStaysOnTopHint);
    splash->setEnabled(false); //Prevent user from closing the splash

}

void SplashScreen::show()
{
    splashBackground->show();
    splash->show();
}

void SplashScreen::close()
{
    splash->close();
    splashBackground->close();
}
