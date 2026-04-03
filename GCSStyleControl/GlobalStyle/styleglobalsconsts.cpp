#include "GCSStyleControl/GlobalStyle/styleglobalsconsts.h"
#include <QDebug>
#include "QApplication"
#include "QDesktopWidget"
#include "QScreen"
#include <QMainWindow>
#include "mainwindowglobalcontext.h"

StyleGlobalConsts::StyleGlobalConsts(QObject *parent) : QObject(parent)
{
    windowWidth();
    windowHeight();
    m_aspectFactor = getAspectFactor();
}

StyleGlobalConsts* StyleGlobalConsts::m_instance;

StyleGlobalConsts* StyleGlobalConsts::getInstance()
{
    if (StyleGlobalConsts::m_instance == nullptr)
    {
        StyleGlobalConsts::m_instance = new StyleGlobalConsts(nullptr);
    }
    return StyleGlobalConsts::m_instance;
}

int StyleGlobalConsts::windowWidth()
{
    QScreen *screen = QGuiApplication::primaryScreen();
    QRect  screenGeometry = screen->geometry();
    m_windowWidth = screenGeometry.width();
    return m_windowWidth;
}

int StyleGlobalConsts::windowHeight()
{
    QScreen *screen = QGuiApplication::primaryScreen();
    QRect  screenGeometry = screen->geometry();
    m_windowHeight = screenGeometry.height();
    return m_windowHeight;
}

double StyleGlobalConsts::getRatio()
{
#ifdef __android__
    m_aspectRatio = (double) m_windowWidth/m_windowHeight;
    m_aspectRatio = m_aspectRatio * 0.4616;
#else
    m_aspectRatio = 1;
#endif
    return m_aspectRatio;
}

double StyleGlobalConsts::getMarginRatio()
{
#ifdef __android__
    m_aspectRatio = (double) m_windowWidth/m_windowHeight;
    m_aspectRatio = 2.1667/m_aspectRatio;
#else
    m_aspectRatio = 1;
#endif
    return m_aspectRatio;
}

double StyleGlobalConsts::getAspectRatio(){
#ifdef __android__
    m_aspectRatio = (double) m_windowWidth/m_windowHeight;
#else
    m_aspectRatio = 1;
#endif
    return m_aspectRatio;
}

double StyleGlobalConsts::getAspectFactor()
{    double getSmallerSize = 0;
       if(m_windowWidth > m_windowHeight){
           getSmallerSize = m_windowHeight;
       }
       else
       {
           getSmallerSize = m_windowWidth;
       }
 #ifdef __android__

        if(getSmallerSize >= 2300)
        {
            return m_windowWidth;
        }
        if(getSmallerSize >= 2000 && getSmallerSize <= 2299)
        {
            return m_windowWidth;
        }
        if(m_windowWidth <= 1920 && m_windowWidth >= 1200)
        {
            return m_windowWidth;
        }
        if(getSmallerSize <= 1999 && getSmallerSize >= 1800)
        {
            return m_windowWidth;
        }
        if(getSmallerSize <= 1799 && getSmallerSize >= 1600)
        {
            return m_windowWidth;
        }
        if(getSmallerSize <= 1599 && getSmallerSize >= 1400)
        {
            return m_windowWidth;
        }
        if(getSmallerSize <= 1399 && getSmallerSize >= 1200)
        {
            return m_windowWidth;
        }
        if(getSmallerSize <= 1199 && getSmallerSize >= 1000)
        {
            return m_windowWidth;
        }
        if(getSmallerSize <= 999 && getSmallerSize >= 800)
        {
            return m_windowWidth;
        }
        if(getSmallerSize < 800)
        {
            return m_windowWidth;
        }
        if(getSmallerSize <= 720 && getSmallerSize >= 1600 )
        {
            return m_windowWidth;
        }
#else

        if(getSmallerSize >= 2000)
        {
            return m_windowWidth;
        }
        if(getSmallerSize <= 1999 && getSmallerSize >= 1800)
        {
            return m_windowWidth;
        }
        if(getSmallerSize <= 1799 && getSmallerSize >= 1600)
        {
            return m_windowWidth;
        }
        if(getSmallerSize <= 1599 && getSmallerSize >= 1400)
        {
            return m_windowWidth;
        }
        if(getSmallerSize <= 1399 && getSmallerSize >= 1200)
        {
            return m_windowWidth;
        }
        if(getSmallerSize <= 1199 && getSmallerSize >= 1000)
        {
            return m_windowWidth;
        }
        if(getSmallerSize <= 999 && getSmallerSize >= 800)
        {
            return m_windowWidth;
        }
        if(getSmallerSize < 800)
        {
            return m_windowWidth;
        }
#endif
        return m_windowWidth;
}

double StyleGlobalConsts::getRectWidth()
{
    m_rectWidth = m_windowWidth * 0.483;
    return m_rectWidth;
}

double StyleGlobalConsts::getRectHeight()
{
#ifdef __android__
    m_rectHeight = m_windowHeight * 0.8;
#else
    m_rectHeight = m_windowHeight * 0.725;
#endif
    return m_rectHeight;
}

double StyleGlobalConsts::getVehicleDetailsRectWidth()
{
    m_vehicleDetailsRectWidth = m_rectWidth * 0.4;
    return m_vehicleDetailsRectWidth;
}

double StyleGlobalConsts::getVehicleDetailsRectHeight()
{
    m_vehicleDetailsRectHeight = m_rectHeight * 0.8;
    return m_vehicleDetailsRectHeight;
}

double StyleGlobalConsts::getSwitchWidth()
{
#ifdef __android__
    m_switchWidth = m_windowWidth * 0.038;
#else
    m_switchWidth = m_windowWidth * 0.0213;
#endif
    return m_switchWidth;
}

double StyleGlobalConsts::getSwitchHeight()
{
#ifdef __android__
    m_switchHeight = m_windowHeight * 0.038;
#else
    m_switchHeight = m_windowHeight * 0.021;
#endif
    return m_switchHeight;
}

double StyleGlobalConsts::getSwitchRadius()
{
    m_switchRadius = m_windowHeight * 0.028;
    return m_switchRadius;
}

double StyleGlobalConsts::defaultButtonWidth()
{
#ifdef __android__
    if(m_windowWidth >= 2300)
    {
        m_defaultButtonWidth = m_windowWidth * 0.12;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_defaultButtonWidth = m_windowWidth * 0.12;
    }
    if(m_windowWidth <= 1920 && m_windowWidth >= 1200)
    {
        m_defaultButtonWidth = m_windowWidth * 0.12;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_defaultButtonWidth = m_windowWidth * 0.1;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_defaultButtonWidth = m_windowWidth * 0.12;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_defaultButtonWidth = m_windowWidth * 0.12;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_defaultButtonWidth = m_windowWidth * 0.12;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_defaultButtonWidth = m_windowWidth * 0.12;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_defaultButtonWidth = m_windowWidth * 0.12;
    }
    if(m_windowWidth < 800){
        m_defaultButtonWidth = m_windowWidth * 0.12;
    }
#else
    if(m_windowWidth >= 2300)
    {
        m_defaultButtonWidth = m_windowWidth * 0.08;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_defaultButtonWidth = m_windowWidth * 0.08;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_defaultButtonWidth = m_windowWidth * 0.08;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_defaultButtonWidth = m_windowWidth * 0.08;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_defaultButtonWidth = m_windowWidth * 0.08;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_defaultButtonWidth = m_windowWidth * 0.08;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_defaultButtonWidth = m_windowWidth * 0.08;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_defaultButtonWidth = m_windowWidth * 0.08;
    }
    if(m_windowWidth < 800){
        m_defaultButtonWidth = m_windowWidth *0.08;
    }
#endif
    return m_defaultButtonWidth;
}

double StyleGlobalConsts::defaultButtonHeight()
{
#ifdef __android__
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_defaultButtonHeight = m_windowHeight * 0.045;
    }
    else
        m_defaultButtonHeight = m_windowHeight * 0.065; //0.07
#else
    if(m_windowWidth >= 2300)
    {
        m_defaultButtonHeight = m_windowWidth * 0.038;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_defaultButtonHeight = m_windowHeight * 0.038;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_defaultButtonHeight = m_windowHeight * 0.038;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_defaultButtonHeight = m_windowHeight * 0.045;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_defaultButtonHeight = m_windowHeight *0.036;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_defaultButtonHeight = m_windowHeight * 0.038;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_defaultButtonHeight = m_windowHeight * 0.038;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_defaultButtonHeight = m_windowHeight * 0.038;
    }
    if(m_windowWidth < 800){
        m_defaultButtonHeight = m_windowHeight * 0.038;
    }
#endif
    return m_defaultButtonHeight;
}

double StyleGlobalConsts::defaultButtonRadius()
{
#ifdef __android__
    m_defaultButtonRadius = m_windowHeight * 0.06;
#else
    m_defaultButtonRadius = m_windowHeight * 0.0056;
#endif
    return m_defaultButtonRadius;
}

double StyleGlobalConsts::updateButtonWidth()
{
    m_updateButtonWidth = m_windowWidth * 0.145;
    return m_updateButtonWidth;
}

double StyleGlobalConsts::updateButtonHeight()
{
#ifdef __android__
    m_updateButtonHeight = m_windowHeight * 0.07;
#else
    m_updateButtonHeight = m_windowHeight * 0.05;
#endif
    return m_updateButtonHeight;
}

double StyleGlobalConsts::rpaSettingsTextEditWidth()
{
    m_rpaSettingsTextEditWidth = m_windowWidth * 0.262;
    return m_rpaSettingsTextEditWidth;
}

double StyleGlobalConsts::rpaSettingsTextEditHeight()
{
#ifdef __android__
    m_rpaSettingsTextEditHeight = m_windowHeight * 0.09;
#else
    m_rpaSettingsTextEditHeight = m_windowHeight * 0.07;
#endif
    return m_rpaSettingsTextEditHeight;
}

double StyleGlobalConsts::rpaSettingsTextEditRadius()
{
    m_rpaSettingsTextEditRadius = m_rectHeight * 0.01;
    return m_rpaSettingsTextEditRadius;
}

int StyleGlobalConsts::getMessageBoxTextPixelSize()
{
#ifdef __android__
    if(m_windowWidth >= 2300)
    {
        m_messageBoxTextPixelSize = LARGE_1 + 8;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_messageBoxTextPixelSize = LARGE_2 + 8;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_messageBoxTextPixelSize = MEDIUM_2 + 8;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_messageBoxTextPixelSize = MEDIUM_4 + 8;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_messageBoxTextPixelSize = SMALL_1 + 8;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_messageBoxTextPixelSize = SMALL_2 + 8;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_messageBoxTextPixelSize = SMALL_3 + 8;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_messageBoxTextPixelSize = TINY_1 + 8;
    }
    if(m_windowWidth < 800)
    {
        m_messageBoxTextPixelSize = TINY_2 + 8;
    }

#else

    if(m_windowWidth >= 2000)
    {
        m_messageBoxTextPixelSize = MEDIUM_1;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_messageBoxTextPixelSize = MEDIUM_2;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_messageBoxTextPixelSize = MEDIUM_3;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_messageBoxTextPixelSize = MEDIUM_4;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_messageBoxTextPixelSize = SMALL_1;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_messageBoxTextPixelSize = SMALL_2;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_messageBoxTextPixelSize = SMALL_3;
    }
    if(m_windowWidth < 800)
    {
        m_messageBoxTextPixelSize = TINY_1;
    }
#endif
    return m_messageBoxTextPixelSize;
}

int StyleGlobalConsts::getNavbarHeadingPixelSize()
{
#ifdef __android__
    if(m_windowWidth >= 2300)
    {
        m_navbarHeadingPixelSize = LARGE_1 + 12;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_navbarHeadingPixelSize = LARGE_1 + 9;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_navbarHeadingPixelSize = LARGE_1 + 6;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_navbarHeadingPixelSize = LARGE_2 + 4;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_navbarHeadingPixelSize = LARGE_3 + 4;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_navbarHeadingPixelSize = LARGE_4 + 4;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_navbarHeadingPixelSize = MEDIUM_1 + 4;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_navbarHeadingPixelSize = MEDIUM_2 + 4;
    }
    if(m_windowWidth < 800)
    {
        m_navbarHeadingPixelSize = MEDIUM_3 + 2;
    }

#else
    if(m_windowWidth >= 2000)
    {
        m_navbarHeadingPixelSize = LARGE_1;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_navbarHeadingPixelSize = MEDIUM_1;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_navbarHeadingPixelSize = LARGE_3;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_navbarHeadingPixelSize = LARGE_4;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_navbarHeadingPixelSize = MEDIUM_4;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_navbarHeadingPixelSize = MEDIUM_2;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_navbarHeadingPixelSize = MEDIUM_3;
    }
    if(m_windowWidth < 800)
    {
        m_navbarHeadingPixelSize = MEDIUM_4;
    }

#endif
    return m_navbarHeadingPixelSize;
}

int StyleGlobalConsts::getAboutTextPixelSize()
{
#ifdef __android__
    if(m_windowWidth >= 2300)
    {
        m_navbarHeadingPixelSize = LARGE_1 + 12;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_navbarHeadingPixelSize = LARGE_1 + 9;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_navbarHeadingPixelSize = LARGE_1 + 6;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_navbarHeadingPixelSize = LARGE_2 + 4;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_navbarHeadingPixelSize = LARGE_3 + 4;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_navbarHeadingPixelSize = LARGE_4 + 4;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_navbarHeadingPixelSize = MEDIUM_1 + 4;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_navbarHeadingPixelSize = MEDIUM_2 + 4;
    }
    if(m_windowWidth < 800)
    {
        m_navbarHeadingPixelSize = MEDIUM_3 + 2;
    }

#else
    if(m_windowWidth >= 2000)
    {
        m_navbarHeadingPixelSize = LARGE_1;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_navbarHeadingPixelSize = LARGE_3;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_navbarHeadingPixelSize = LARGE_3;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_navbarHeadingPixelSize = MEDIUM_4;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_navbarHeadingPixelSize = MEDIUM_1;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_navbarHeadingPixelSize = MEDIUM_2;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_navbarHeadingPixelSize = MEDIUM_3;
    }
    if(m_windowWidth < 800)
    {
        m_navbarHeadingPixelSize = MEDIUM_4;
    }

#endif
    return m_navbarHeadingPixelSize;
}

int StyleGlobalConsts:: getScreenHeaderPixelSize(){


    if(m_windowWidth >= 2300)
    {
        m_rpaSettingsLabelPixelSize = LARGE_1;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_rpaSettingsLabelPixelSize = LARGE_2;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_rpaSettingsLabelPixelSize = LARGE_4;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_rpaSettingsLabelPixelSize = MEDIUM_2;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_rpaSettingsLabelPixelSize = MEDIUM_3;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_rpaSettingsLabelPixelSize = MEDIUM_4;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_rpaSettingsLabelPixelSize = SMALL_1;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_rpaSettingsLabelPixelSize = SMALL_2;
    }
    if(m_windowWidth < 800)
    {
        m_rpaSettingsLabelPixelSize = SMALL_3;
    }
    return m_rpaSettingsLabelPixelSize;

}

int StyleGlobalConsts::getTextEditPixelSize()
{
#ifdef __android__
    if(m_windowWidth >= 2300)
    {
        m_textEditPixelSize = MEDIUM_4 ; // + 3
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_textEditPixelSize = MEDIUM_4;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_textEditPixelSize = SMALL_1;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_textEditPixelSize = SMALL_1;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_textEditPixelSize = SMALL_3;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_textEditPixelSize = SMALL_1 * 0.75;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_textEditPixelSize = SMALL_1;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_textEditPixelSize = SMALL_1;
    }
    if(m_windowWidth < 800)
    {
        m_textEditPixelSize = SMALL_1;
    }

#else
    if(m_windowWidth >= 2000)
    {
        m_textEditPixelSize = LARGE_3;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_textEditPixelSize = LARGE_4;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_textEditPixelSize = MEDIUM_3;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_textEditPixelSize = MEDIUM_3;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_textEditPixelSize = MEDIUM_4;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_textEditPixelSize = MEDIUM_4;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_textEditPixelSize = SMALL_1;
    }
    if(m_windowWidth < 800)
    {
        m_textEditPixelSize = SMALL_2;
    }
#endif
#ifdef __android__
    return m_textEditPixelSize * 1.7;
#else
    return m_textEditPixelSize;
#endif
}

int StyleGlobalConsts::getButtonPixelSize()
{
#ifdef __android__
    if(m_windowWidth >= 2300)
    {
        m_ButtonPixelSize = LARGE_1;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_ButtonPixelSize = LARGE_1;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_ButtonPixelSize = MEDIUM_1 ;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_ButtonPixelSize = LARGE_4;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_ButtonPixelSize = MEDIUM_1;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_ButtonPixelSize = MEDIUM_2;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_ButtonPixelSize = MEDIUM_3;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_ButtonPixelSize = MEDIUM_4;
    }
    if(m_windowWidth < 800)
    {
        m_ButtonPixelSize = SMALL_1;
    }

#else
    if(m_windowWidth >= 2000)
    {
        m_ButtonPixelSize = LARGE_3;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_ButtonPixelSize = LARGE_4;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_ButtonPixelSize = MEDIUM_1;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_ButtonPixelSize = MEDIUM_2;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_ButtonPixelSize = SMALL_1;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_ButtonPixelSize = MEDIUM_4;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_ButtonPixelSize = SMALL_1;
    }
    if(m_windowWidth < 800)
    {
        m_ButtonPixelSize = SMALL_2;
    }

#endif
#ifdef __android__
    return m_ButtonPixelSize * 1.35;
#else
    return m_ButtonPixelSize;
#endif
}

int StyleGlobalConsts::getTextEditLabelPixelSize()
{
    if(m_windowWidth >= 2300)
    {
        m_textEditLabelPixelSize = LARGE_1;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_textEditLabelPixelSize = LARGE_3;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_textEditLabelPixelSize = SMALL_2;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_textEditLabelPixelSize = MEDIUM_4;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_textEditLabelPixelSize = SMALL_1;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1300)
    {
        m_textEditLabelPixelSize = SMALL_3;
    }
    if(m_windowWidth <= 1299 && m_windowWidth >= 1200)
    {
        m_textEditLabelPixelSize = SMALL_4;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1100)
    {
        m_textEditLabelPixelSize = SMALL_4;
    }
    if(m_windowWidth <= 1099 && m_windowWidth >= 1000)
    {
        m_textEditLabelPixelSize = TINY_1;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_textEditLabelPixelSize = TINY_2;
    }
    if(m_windowWidth < 800)
    {
        m_textEditLabelPixelSize = TINY_3;
    }
#ifdef __android__
    return m_textEditLabelPixelSize * 1.2;
#else
    return m_textEditLabelPixelSize;
#endif
}

int StyleGlobalConsts::getRPASettingsLabelPixelSize()
{
#ifdef __android__
    if(m_windowWidth >= 2300)
    {
        m_rpaSettingsLabelPixelSize = LARGE_1;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_rpaSettingsLabelPixelSize = LARGE_2;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_rpaSettingsLabelPixelSize = LARGE_4;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_rpaSettingsLabelPixelSize = MEDIUM_2;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_rpaSettingsLabelPixelSize = MEDIUM_3;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_rpaSettingsLabelPixelSize = MEDIUM_4;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_rpaSettingsLabelPixelSize = SMALL_1;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_rpaSettingsLabelPixelSize = SMALL_2;
    }
    if(m_windowWidth < 800)
    {
        m_rpaSettingsLabelPixelSize = SMALL_3;
    }
#else
    if(m_windowWidth >= 2300)
    {
        m_rpaSettingsLabelPixelSize = LARGE_1;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_rpaSettingsLabelPixelSize = LARGE_2;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_rpaSettingsLabelPixelSize = MEDIUM_4;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_rpaSettingsLabelPixelSize = MEDIUM_2;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_rpaSettingsLabelPixelSize = MEDIUM_3;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_rpaSettingsLabelPixelSize = SMALL_5;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_rpaSettingsLabelPixelSize = SMALL_1;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_rpaSettingsLabelPixelSize = SMALL_2;
    }
    if(m_windowWidth < 800)
    {
        m_rpaSettingsLabelPixelSize = SMALL_3;
    }
#endif

#ifdef __android__
    return m_rpaSettingsLabelPixelSize * 1.15;
#else
    return m_rpaSettingsLabelPixelSize;
#endif
}

int StyleGlobalConsts::getTinyLabelPixelSize(){

    if(m_windowWidth >= 2300)
    {
        m_smallLabelPixelSize = MEDIUM_2;//LARGE_2;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_smallLabelPixelSize = SMALL_1;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_smallLabelPixelSize = SMALL_2;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_smallLabelPixelSize = SMALL_3;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_smallLabelPixelSize = SMALL_4;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1300)
    {
        m_smallLabelPixelSize = TINY_1;
    }
    if(m_windowWidth <= 1299 && m_windowWidth >= 1200)
    {
        m_smallLabelPixelSize = TINY_2;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1100)
    {
        m_smallLabelPixelSize = TINY_2;
    }
    if(m_windowWidth <= 1099 && m_windowWidth >= 1000)
    {
        m_smallLabelPixelSize = TINY_4;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_smallLabelPixelSize = TINY_4;
    }
    if(m_windowWidth < 800)
    {
        m_smallLabelPixelSize = TINY_4;
    }
#ifdef __android__
    return m_smallLabelPixelSize * 1.5;
#else
    return m_smallLabelPixelSize;
#endif
}

int StyleGlobalConsts::getSmallLabelPixelSize()
{
    if(m_windowWidth >= 2300)
    {
        m_smallLabelPixelSize = LARGE_2;//LARGE_2;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_smallLabelPixelSize = MEDIUM_1;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_smallLabelPixelSize =  MEDIUM_4;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_smallLabelPixelSize = SMALL_2 ;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_smallLabelPixelSize = SMALL_2;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1300)
    {
        m_smallLabelPixelSize = SMALL_5;
    }
    if(m_windowWidth <= 1299 && m_windowWidth >= 1200)
    {
        m_smallLabelPixelSize = SMALL_4;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1100)
    {
        m_smallLabelPixelSize = TINY_1;
    }
    if(m_windowWidth <= 1099 && m_windowWidth >= 1000)
    {
        m_smallLabelPixelSize = TINY_2;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_smallLabelPixelSize = TINY_3;
    }
    if(m_windowWidth < 800)
    {
        m_smallLabelPixelSize = TINY_4;
    }
#ifdef __android__
    return m_smallLabelPixelSize * 1.5;
#else
    return m_smallLabelPixelSize;
#endif
}

int StyleGlobalConsts::getConnectedLabelPixelSize()
{
    if(m_windowWidth >= 2300)
    {
        m_connectedLabelPixelSize = LARGE_4;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_connectedLabelPixelSize = MEDIUM_2;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_connectedLabelPixelSize = SMALL_1;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_connectedLabelPixelSize = SMALL_3;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_connectedLabelPixelSize = SMALL_4;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_connectedLabelPixelSize = SMALL_4;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_connectedLabelPixelSize = TINY_2;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_connectedLabelPixelSize = TINY_3;
    }
    if(m_windowWidth < 800)
    {
        m_connectedLabelPixelSize = TINY_4;
    }
    return m_connectedLabelPixelSize;
}

int StyleGlobalConsts::getMinMaxLabelPixelSize()
{
    if(m_windowWidth >= 2300)
    {
        m_minMaxLabelPixelSize = LARGE_3;//LARGE_3;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_minMaxLabelPixelSize = MEDIUM_1;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_minMaxLabelPixelSize = SMALL_5;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_minMaxLabelPixelSize = SMALL_2;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_minMaxLabelPixelSize = SMALL_3;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_minMaxLabelPixelSize = TINY_1;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_minMaxLabelPixelSize = TINY_2;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_minMaxLabelPixelSize = TINY_3;
    }
    if(m_windowWidth < 800)
    {
        m_minMaxLabelPixelSize = TINY_3;
    }
    return m_minMaxLabelPixelSize;
}

int StyleGlobalConsts::getMainLabelPixelSixe()
{
#ifdef __android__
    if(m_windowWidth >= 2300)
    {
        m_mainLabelPixelSize = LARGE_1;
    }
    if(m_windowWidth >= 2000 && m_windowWidth <= 2299)
    {
        m_mainLabelPixelSize = LARGE_1;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_mainLabelPixelSize = LARGE_1 ;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_mainLabelPixelSize = LARGE_3;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_mainLabelPixelSize = LARGE_4;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_mainLabelPixelSize = MEDIUM_1;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_mainLabelPixelSize = MEDIUM_2;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_mainLabelPixelSize = MEDIUM_3;
    }
    if(m_windowWidth < 800)
    {
        m_mainLabelPixelSize = MEDIUM_4;
    }

#else
    if(m_windowWidth >= 2000)
    {
        m_mainLabelPixelSize = LARGE_1;
    }
    if(m_windowWidth <= 1999 && m_windowWidth >= 1800)
    {
        m_mainLabelPixelSize = LARGE_2;
    }
    if(m_windowWidth <= 1799 && m_windowWidth >= 1600)
    {
        m_mainLabelPixelSize = LARGE_3;
    }
    if(m_windowWidth <= 1599 && m_windowWidth >= 1400)
    {
        m_mainLabelPixelSize = LARGE_4;
    }
    if(m_windowWidth <= 1399 && m_windowWidth >= 1200)
    {
        m_mainLabelPixelSize = MEDIUM_1;
    }
    if(m_windowWidth <= 1199 && m_windowWidth >= 1000)
    {
        m_mainLabelPixelSize = MEDIUM_2;
    }
    if(m_windowWidth <= 999 && m_windowWidth >= 800)
    {
        m_mainLabelPixelSize = MEDIUM_3;
    }
    if(m_windowWidth < 800)
    {
        m_mainLabelPixelSize = MEDIUM_4;
    }
#endif

    return m_mainLabelPixelSize;
}

int StyleGlobalConsts::getCameraScrollViewHeight()
{
    if(m_windowHeight == 600)
    {
        m_cameraScrollViewHeight = 2700;
    }
    else if(m_windowHeight == 720)
    {
        m_cameraScrollViewHeight = 3200;
    }
    else if(m_windowHeight == 768)
    {
        m_cameraScrollViewHeight = 3400;
    }
    else if(m_windowHeight == 800)
    {
        m_cameraScrollViewHeight = 3700;
    }
    else if(m_windowHeight == 900)
    {
        m_cameraScrollViewHeight = 4000;
    }
    else if(m_windowHeight == 1024)
    {
        m_cameraScrollViewHeight = 4550;
    }
    else if(m_windowHeight == 1050)
    {
        m_cameraScrollViewHeight = 4700;
    }
    else if(m_windowHeight == 1080)
    {
        m_cameraScrollViewHeight = 4500;
    }
    else
    {
        m_cameraScrollViewHeight = 4500;
    }

    return m_cameraScrollViewHeight;
}

int StyleGlobalConsts::getSerialParamScrollViewHeight()
{

    if(m_windowHeight == 600)
    {
        m_serialParamScrollViewHeight = 900;
    }
    else if(m_windowHeight == 720)
    {
        m_serialParamScrollViewHeight = 1100;
    }
    else if(m_windowHeight == 768)
    {
        m_serialParamScrollViewHeight = 1200;
    }
    else if(m_windowHeight == 800)
    {
        m_serialParamScrollViewHeight = 1270;
    }
    else if(m_windowHeight == 900)
    {
        m_serialParamScrollViewHeight = 1230;
    }
    else if(m_windowHeight == 1024)
    {
        m_serialParamScrollViewHeight = 1400;
    }
    else if(m_windowHeight == 1050)
    {
        m_serialParamScrollViewHeight = 1500;
    }
    else if(m_windowHeight == 1080)
    {
        m_serialParamScrollViewHeight = 1600;
    }
    else
    {
        m_serialParamScrollViewHeight = 1730;
    }

    return m_serialParamScrollViewHeight;
}

int StyleGlobalConsts::getBatteryFailsafeScrollViewHeight()
{
    if(m_windowHeight == 600)
    {
        m_batteryFailsafeScrollViewHeight = 570;
    }
    else if(m_windowHeight == 720)
    {
        m_batteryFailsafeScrollViewHeight = 790;
    }
    else if(m_windowHeight == 768)
    {
        m_batteryFailsafeScrollViewHeight = 850;
    }
    else if(m_windowHeight == 800)
    {
        m_batteryFailsafeScrollViewHeight = 900;
    }
    else if(m_windowHeight == 900)
    {
        m_batteryFailsafeScrollViewHeight = 950;
    }
    else if(m_windowHeight == 1024)
    {
        m_batteryFailsafeScrollViewHeight = 1070;
    }
    else if(m_windowHeight == 1050)
    {
        m_batteryFailsafeScrollViewHeight = 1100;
    }
    else if(m_windowHeight == 1080)
    {
        m_batteryFailsafeScrollViewHeight = 1170;
    }
    else
    {
        m_batteryFailsafeScrollViewHeight = 1230;
    }

    return m_batteryFailsafeScrollViewHeight;
}

int StyleGlobalConsts::getFlowSettingScrollViewHeight()
{
    if(m_windowHeight == 600)
    {
        m_flowsettingScrollViewHeight = 570;
    }
    else if(m_windowHeight == 720)
    {
        m_flowsettingScrollViewHeight = 790;
    }
    else if(m_windowHeight == 768)
    {
        m_flowsettingScrollViewHeight = 750;
    }
    else if(m_windowHeight == 800)
    {
        m_flowsettingScrollViewHeight = 900;
    }
    else if(m_windowHeight == 900)
    {
        m_flowsettingScrollViewHeight = 950;
    }
    else if(m_windowHeight == 1024)
    {
        m_flowsettingScrollViewHeight = 1070;
    }
    else if(m_windowHeight == 1050)
    {
        m_flowsettingScrollViewHeight = 1100;
    }
    else if(m_windowHeight == 1080)
    {
        m_flowsettingScrollViewHeight = 1170;
    }
    else
    {
        m_flowsettingScrollViewHeight = 1200;
    }
    return m_flowsettingScrollViewHeight;
}

int StyleGlobalConsts::getReturnToLaunchScrollViewHeight()
{
    if(m_windowHeight == 600)
    {
        m_returnToLaunchScrollViewHeight = 500;
    }
    else if(m_windowHeight == 720)
    {
        m_returnToLaunchScrollViewHeight = 690;
    }
    else if(m_windowHeight == 768)
    {
        m_returnToLaunchScrollViewHeight = 720;
    }
    else if(m_windowHeight == 800)
    {
        m_returnToLaunchScrollViewHeight = 600;
    }
    else if(m_windowHeight == 900)
    {
        m_returnToLaunchScrollViewHeight = 750;
    }
    else if(m_windowHeight == 1024)
    {
        m_returnToLaunchScrollViewHeight = 810;
    }
    else if(m_windowHeight == 1050)
    {
        m_returnToLaunchScrollViewHeight = 900;
    }
    else if(m_windowHeight == 1080)
    {
        m_returnToLaunchScrollViewHeight = 1010;
    }
    else
    {
        m_returnToLaunchScrollViewHeight = 1010;
    }

    return m_returnToLaunchScrollViewHeight;
}

int StyleGlobalConsts::getGeofenceScrollViewHeight()
{
    if(m_windowHeight == 600)
    {
        m_geofenceScrollViewHeight = 400;
    }
    else if(m_windowHeight == 720)
    {
        m_geofenceScrollViewHeight = 500;
    }
    else if(m_windowHeight == 768)
    {
        m_geofenceScrollViewHeight = 455;
    }
    else if(m_windowHeight == 800)
    {
        m_geofenceScrollViewHeight = 460;
    }
    else if(m_windowHeight == 900)
    {
        m_geofenceScrollViewHeight = 500;
    }
    else if(m_windowHeight == 1024)
    {
        m_geofenceScrollViewHeight = 540;
    }
    else if(m_windowHeight == 1050)
    {
        m_geofenceScrollViewHeight = 570;
    }
    else if(m_windowHeight == 1080)
    {
        m_geofenceScrollViewHeight = 720;
    }
    else
    {
        m_geofenceScrollViewHeight = 720;
    }
    return m_geofenceScrollViewHeight;
}

int StyleGlobalConsts::getFailsafeTriggerScrollViewHeight()
{

    if(m_windowHeight == 600)
    {
        m_failsafeTriggerScrollViewHeight = 350;
    }
    else if(m_windowHeight == 720)
    {
        m_failsafeTriggerScrollViewHeight = 480;
    }
    else if(m_windowHeight == 768)
    {
        m_failsafeTriggerScrollViewHeight = 425;
    }
    else if(m_windowHeight == 800)
    {
        m_failsafeTriggerScrollViewHeight = 460;
    }
    else if(m_windowHeight == 900)
    {
        m_failsafeTriggerScrollViewHeight = 500;
    }
    else if(m_windowHeight == 1024)
    {
        m_failsafeTriggerScrollViewHeight = 540;
    }
    else if(m_windowHeight == 1050)
    {
        m_failsafeTriggerScrollViewHeight = 570;
    }
    else if(m_windowHeight == 1080)
    {
        m_failsafeTriggerScrollViewHeight = 700;
    }
    else
    {
        m_failsafeTriggerScrollViewHeight = 700;
    }
    return m_failsafeTriggerScrollViewHeight;
}

int StyleGlobalConsts::getArmingChecksScrollViewHeight()
{
    if(m_windowHeight == 600)
    {
        m_armingChecksScrollViewHeight = 680;
    }
    else if(m_windowHeight == 720)
    {
        m_armingChecksScrollViewHeight = 1020;
    }
    else if(m_windowHeight == 768)
    {
        m_armingChecksScrollViewHeight = 1030;
    }
    else if(m_windowHeight == 800)
    {
        m_armingChecksScrollViewHeight = 1100;
    }
    else if(m_windowHeight == 900)
    {
        m_armingChecksScrollViewHeight = 1250;
    }
    else if(m_windowHeight == 1024)
    {
        m_armingChecksScrollViewHeight = 1330;
    }
    else if(m_windowHeight == 1050)
    {
        m_armingChecksScrollViewHeight = 1400;
    }
    else if(m_windowHeight == 1080)
    {
        m_armingChecksScrollViewHeight = 1570;
    }
    else
    {
        m_armingChecksScrollViewHeight = 1570;
    }
    return m_armingChecksScrollViewHeight;
}

int StyleGlobalConsts::getGeneralSettingsScrollViewHeight()
{
    if(m_windowHeight == 600)
    {
        m_generalSettingsScrollViewHeight = 680;
    }
    else if(m_windowHeight == 720)
    {
        m_generalSettingsScrollViewHeight = 800;
    }
    else if(m_windowHeight == 768)
    {
        m_generalSettingsScrollViewHeight = 785;
    }
    else if(m_windowHeight == 800)
    {
        m_generalSettingsScrollViewHeight = 800;
    }
    else if(m_windowHeight == 900)
    {
        m_generalSettingsScrollViewHeight = 800;
    }
    else if(m_windowHeight == 1024)
    {
        m_generalSettingsScrollViewHeight = 960;
    }
    else if(m_windowHeight == 1050)
    {
        m_generalSettingsScrollViewHeight = 970;
    }
    else if(m_windowHeight == 1080)
    {
        m_generalSettingsScrollViewHeight = 1200;
    }
    else
    {
        m_generalSettingsScrollViewHeight = 1230;
    }

    return m_generalSettingsScrollViewHeight;
}

int StyleGlobalConsts::getHerelinkSettingsScrollViewHeight()
{

    if(m_windowHeight == 600)
    {
        m_herelinkSettingsScrollViewHeight = 680;
    }
    else if(m_windowHeight == 720)
    {
        m_herelinkSettingsScrollViewHeight = 800;
    }
    else if(m_windowHeight == 768)
    {
        m_herelinkSettingsScrollViewHeight = 1070;
    }
    else if(m_windowHeight == 800)
    {
        m_herelinkSettingsScrollViewHeight = 800;
    }
    else if(m_windowHeight == 900)
    {
        m_herelinkSettingsScrollViewHeight = 800;
    }
    else if(m_windowHeight == 1024)
    {
        m_herelinkSettingsScrollViewHeight = 960;
    }
    else if(m_windowHeight == 1050)
    {
        m_herelinkSettingsScrollViewHeight = 970;
    }
    else if(m_windowHeight == 1080)
    {
        m_herelinkSettingsScrollViewHeight = 1400;
    }
    else
    {
        m_herelinkSettingsScrollViewHeight = 1500;
    }
    return m_herelinkSettingsScrollViewHeight;
}

int StyleGlobalConsts::getFlightModesScrollViewHeight()
{
    if(m_windowHeight == 600)
    {
        m_flightModesScrollViewHeight = 680;
    }
    else if(m_windowHeight == 720)
    {
        m_flightModesScrollViewHeight = 1100;
    }
    else if(m_windowHeight == 768)
    {
        m_flightModesScrollViewHeight = 1100;
    }
    else if(m_windowHeight == 800)
    {
        m_flightModesScrollViewHeight = 1200;
    }
    else if(m_windowHeight == 900)
    {
        m_flightModesScrollViewHeight = 1250;
    }
    else if(m_windowHeight == 1024)
    {
        m_flightModesScrollViewHeight = 1450;
    }
    else if(m_windowHeight == 1050)
    {
        m_flightModesScrollViewHeight = 1430;
    }
    else if(m_windowHeight == 1080)
    {
        m_flightModesScrollViewHeight = 1500;
    }
    else
    {
        m_flightModesScrollViewHeight = 1530;
    }
    return m_flightModesScrollViewHeight;
}

int StyleGlobalConsts::getRCCalibrationScrollViewHeight()
{
    if(m_windowHeight == 600)
    {
        m_rcCalibrationScrollViewHeight = 680;
    }
    else if(m_windowHeight == 720)
    {
        m_rcCalibrationScrollViewHeight = 1200;
    }
    else if(m_windowHeight == 768)
    {
        m_rcCalibrationScrollViewHeight = 1270;
    }
    else if(m_windowHeight == 800)
    {
        m_rcCalibrationScrollViewHeight = 1300;
    }
    else if(m_windowHeight == 900)
    {
        m_rcCalibrationScrollViewHeight = 1400;
    }
    else if(m_windowHeight == 1024)
    {
        m_rcCalibrationScrollViewHeight = 1350;
    }
    else if(m_windowHeight == 1050)
    {
        m_rcCalibrationScrollViewHeight = 1500;
    }
    else if(m_windowHeight == 1080)
    {
        m_rcCalibrationScrollViewHeight = 1700;
    }
    return m_rcCalibrationScrollViewHeight;
}

double  StyleGlobalConsts::getPt_1(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.01 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.01 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_2(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.02 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.02 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_3(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.03 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.03 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_4(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.04 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.04 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_5(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.05 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.05 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_6(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.06 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.06 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_7(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.07 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.07 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_8(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.08 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.08 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_9(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.09 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.09 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_10(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.1 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.1 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_11(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.11 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.11 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_12(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.12 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.12 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_13(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.13 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.13 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_14(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.14 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.14 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_15(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.15 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.15 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_16(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.16 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.16 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_17(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.17 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.17 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_18(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.18 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.18 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_19(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.19 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.19 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_20(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.2 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.2 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_21(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.21 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.21 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_22(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.22 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.22 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_23(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.23 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.23 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_24(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.24 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.24 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_25(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.25 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.25 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_26(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.26 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.26 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_27(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.27 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.27 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_28(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.28 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.28 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_29(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.29 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.29 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}


double  StyleGlobalConsts::getPt_30(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.3 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.3 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_31(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.31 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.31 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_32(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.32 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.32 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_33(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.33 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.33 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_34(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.34 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.34 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_35(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.35 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.35 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_36(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.36 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.36 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_37(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.37 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.37 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_38(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.38 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.38 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_39(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.39 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.39 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}


double  StyleGlobalConsts::getPt_40(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.4 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.4 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_41(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.41 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.41 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_42(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.42 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.42 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_43(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.43 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.43 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_44(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.44 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.44 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_45(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.45 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.45 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_46(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.46 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.46 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_47(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.47 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.47 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_48(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.48 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.48 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_49(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.49 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.49 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}


double  StyleGlobalConsts::getPt_50(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.5 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.5 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_51(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.51 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.51 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_52(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.52 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.52 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_53(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.53 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.53 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_54(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.54 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.54 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_55(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.55 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.55 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_56(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.56 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.56 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_57(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.57 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.57 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_58(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.58 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.58 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_59(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.59 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.59 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}


double  StyleGlobalConsts::getPt_60(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.6 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.6 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_61(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.61 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.61 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_62(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.62 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.62 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_63(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.63 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.63 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_64(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.64 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.64 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_65(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.65 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.8 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_66(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.66 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.66 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_67(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.67 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.67 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_68(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.68 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.68 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_69(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.69 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.69 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}


double  StyleGlobalConsts::getPt_70(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.7 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.7 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_71(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.71 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.71 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_72(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.72 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.72 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_73(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.73 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.73 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_74(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.74 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.74 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_75(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.75 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.75 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_76(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.76 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.76 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_77(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.77 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.77 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_78(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.78 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.78 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_79(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.79 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.79 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}


double  StyleGlobalConsts::getPt_80(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.8 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.8 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_81(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.81 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.81 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_82(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.82 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.82 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_83(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.83 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.83 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_84(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.84 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.84 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_85(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.85 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.85 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_86(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.86 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.86 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_87(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.87 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.87 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_88(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.88 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.88 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_89(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.89 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.89 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}


double  StyleGlobalConsts::getPt_90(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.9 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.9 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_91(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.91 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.91 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_92(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.92 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.92 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_93(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.93 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.93 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_94(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.94 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.94 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_95(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.95 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.95 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_96(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.96 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.96 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_97(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.97 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.97 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_98(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.98 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.98 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_99(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 0.99 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 0.99 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_100(){
    double m_mainLabelPixelSize = 0 ;
#ifdef __android__
    m_mainLabelPixelSize = 1 * m_aspectFactor;
#else
    m_mainLabelPixelSize = 1 * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

double  StyleGlobalConsts::getPt_Custome(double ptVal){
#ifdef __android__
    m_mainLabelPixelSize = ptVal * m_aspectFactor;
#else
    m_mainLabelPixelSize = ptVal * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}


double StyleGlobalConsts::getPt_Custome(double ptValAndroid, double ptValDesktop){
    Q_UNUSED(ptValAndroid);
#ifdef __android__
    m_mainLabelPixelSize = ptValAndroid * m_aspectFactor;
#else
    m_mainLabelPixelSize = ptValDesktop * m_aspectFactor;
#endif
    return m_mainLabelPixelSize;
}

bool StyleGlobalConsts::isCoBrand(){
    return true;
}

bool StyleGlobalConsts::limitAltitude(){
    return alt_limit;
}
bool StyleGlobalConsts::frameLock(){
    return frm_lock;
}
bool StyleGlobalConsts::paramLock(){
    return true;
}

double StyleGlobalConsts::customAltitude(){
    double custom_alt_range = custom_alt;
    QString altUnit = SettingsHandler::getInstance()->getUnitDistance();
    if(altUnit == "fts")
        return SettingsHandler::getInstance()->convertMetersIntoFeets(altUnit, custom_alt_range);
    return custom_alt_range;
}

double StyleGlobalConsts::customSpeed(){
    double custom_speed_range = custom_speed;
    QString speedUnit = SettingsHandler::getInstance()->getUnitSpeed();
    if(speedUnit == "ft/s")
    {
        return SettingsHandler::getInstance()->meterPerSecondToFeetPerSecond(custom_speed_range);
    }
    else if(speedUnit == "mph")
    {
        return SettingsHandler::getInstance()->metersPerSecondToMilesPerHour(custom_speed_range);
    }
    else if(speedUnit == "km/h")
    {
        return SettingsHandler::getInstance()->metersPerSecondToKilometersPerHour(custom_speed_range);
    }
    else if(speedUnit == "kn")
    {
        return SettingsHandler::getInstance()->metersPerSecondToKnots(custom_speed_range);
    }
    return custom_speed_range;
}
