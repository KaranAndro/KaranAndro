#include "GCSStyleControl/LocalStrings/localstrings.h"
#include "mainwindowglobalcontext.h"

LocalStrings::LocalStrings(QObject *parent) : QObject(parent)
{
    this->readLocalStringFile();
    this->readLogsStringFile();


}
LocalStrings* LocalStrings::m_instance;

LocalStrings* LocalStrings::getInstance()
{
    if (LocalStrings::m_instance == nullptr)
    {
        LocalStrings::m_instance = new LocalStrings(nullptr);
    }

    return LocalStrings::m_instance;
}

void LocalStrings::updatedOemStrings(QJsonObject m_oemString)
{
    oemString = m_oemString;
    readLocalStringFile();
}
void LocalStrings::updatedLogsOemStrings(QJsonObject m_oemString)
{
    oemString = m_oemString;
    readLogsStringFile();
}

void LocalStrings::readLocalStringFile()
{
    QByteArray val;
    QString fileName = ":/LocalFiles/LocalStrings.json";
    if(QFile::exists(fileName))
    {
        QFile file(fileName);
        file.open(QIODevice::ReadOnly | QIODevice::Text);
        val = file.readAll();
        file.close();

        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        }
        jsonRootObj = doc.object();
        QJsonObject tempObj = jsonRootObj.value("StringData").toObject();
        for(int i = 0; i < oemString.count() ; i++)
        {
            QString jkey = oemString.keys().at(i);
            QString jval = oemString.value(oemString.keys().at(i)).toString();
            //jsonRootObj.at(0).toObject().value("StringData").toObject().insert(jkey,jval);
            tempObj.insert(jkey,jval);
        }
        jsonRootObj.remove("StringData");
        jsonRootObj.insert("StringData",tempObj);
    }
    else
    {
    }
}
void LocalStrings::readLogsStringFile()
{
    QByteArray val;
    QString fileName = ":/LocalFiles/LogsString.json";
    if(QFile::exists(fileName))
    {
        QFile file(fileName);
        file.open(QIODevice::ReadOnly | QIODevice::Text);
        val = file.readAll();
        file.close();

        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        }
        jsonRootObj1 = doc.object();
        QJsonObject tempObj = jsonRootObj1.value("LogsStringData").toObject();
        for(int i = 0; i < oemString1.count() ; i++)
        {
            QString jkey = oemString1.keys().at(i);
            QString jval = oemString1.value(oemString1.keys().at(i)).toString();
            //jsonRootObj.at(0).toObject().value("LogsStringData").toObject().insert(jkey,jval);
            tempObj.insert(jkey,jval);
        }
        jsonRootObj1.remove("LogsStringData");
        jsonRootObj1.insert("LogsStringData",tempObj);
    }
    else
    {
    }
}

QString LocalStrings::getLocalTextValue(QString textID)
{
    QString x = jsonRootObj.value("StringData").toObject().value(textID).toString();
    if(x == nullptr)
    {
        return  "";
    }
    else
    {
        return x;
    }

    return  nullptr;
}

QString LocalStrings::getLocalLogsTextValue(QString logTextID)
{
    QString y = jsonRootObj1.value("LogsStringData").toObject().value(logTextID).toString();
    if(y == nullptr)
    {
        return  "";
    }
    else
    {
        return y;
    }

    return  nullptr;
}


void LocalStrings::readHellaGCSThemeFile(){
    QByteArray val;
    QString fileName = ":/LocalFiles/HellaGCSTheme.json";

    if(QFile::exists(fileName))
    {
        QFile file(fileName);
        file.open(QIODevice::ReadOnly | QIODevice::Text);
        val = file.readAll();
        file.close();

        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        }
        jsonThemeArray = doc.array();

    }
    else
    {
    }
}

void LocalStrings::setThemeVal(int val)
{

    theme = val;
}

int LocalStrings::getThemeVal()
{
    return theme;
}

void LocalStrings::setThemeData(QString themeID){
    Q_UNUSED(themeID);
    StyleGlobalConsts::getInstance()->m_dropShadowColor = LocalStrings::getInstance()->getThemeData("GCSTheme", "dropShadowColor");
    StyleGlobalConsts::getInstance()->m_backgroundPrimaryColor = LocalStrings::getInstance()->getThemeData("GCSTheme", "backgroundPrimaryColor");

    StyleGlobalConsts::getInstance()->m_themeColor = LocalStrings::getInstance()->getThemeData("GCSTheme", "themeColor");
    StyleGlobalConsts::getInstance()->m_backgroundPrimaryColor = LocalStrings::getInstance()->getThemeData("GCSTheme", "backgroundPrimaryColor");
    StyleGlobalConsts::getInstance()->m_backgroundSecondaryColor= LocalStrings::getInstance()->getThemeData("GCSTheme", "backgroundSecondaryColor");
    StyleGlobalConsts::getInstance()->m_transparentColor = LocalStrings::getInstance()->getThemeData("GCSTheme", "transparentColor");

    StyleGlobalConsts::getInstance()->m_solidButtonTextColor = LocalStrings::getInstance()->getThemeData("GCSTheme", "solidButtonTextColor");
    StyleGlobalConsts::getInstance()->m_buttonHoverColor = LocalStrings::getInstance()->getThemeData("GCSTheme", "buttonHoverColor");
    StyleGlobalConsts::getInstance()->m_buttonTextColor = LocalStrings::getInstance()->getThemeData("GCSTheme", "buttonTextColor");
    StyleGlobalConsts::getInstance()->m_disableButtonColor = LocalStrings::getInstance()->getThemeData("GCSTheme", "disableButtonColor");

    StyleGlobalConsts::getInstance()->m_textPrimaryColor = LocalStrings::getInstance()->getThemeData("GCSTheme", "textPrimaryColor");
    StyleGlobalConsts::getInstance()->m_textSecondaryColor = LocalStrings::getInstance()->getThemeData("GCSTheme", "textSecondaryColor");
    StyleGlobalConsts::getInstance()->m_themeAssetPath = LocalStrings::getInstance()->getThemeData("GCSTheme", "Assets");
    StyleGlobalConsts::getInstance()->m_textFieldDisableColor = LocalStrings::getInstance()->getThemeData("GCSTheme", "disableColour");
    StyleGlobalConsts::getInstance()->m_genericCompColor = LocalStrings::getInstance()->getThemeData("GCSTheme", "genericComponentColor");

    StyleGlobalConsts::getInstance()->m_dropshadowHorizontalOffset = LocalStrings::getInstance()->getThemeData("GCSTheme", "dropshadowHorizontalOffset").toInt();
    StyleGlobalConsts::getInstance()->m_dropshadowVerticalOffset = LocalStrings::getInstance()->getThemeData("GCSTheme", "dropshadowVerticalOffset").toInt();
    StyleGlobalConsts::getInstance()->m_dropshadowRadius = LocalStrings::getInstance()->getThemeData("GCSTheme", "dropshadowRadius").toInt();
    StyleGlobalConsts::getInstance()->m_dropshadowSamples = LocalStrings::getInstance()->getThemeData("GCSTheme", "dropshadowSamples").toInt();

    StyleGlobalConsts::getInstance()->m_rectBG1 = LocalStrings::getInstance()->getThemeData("GCSTheme", "rectBG1");
    StyleGlobalConsts::getInstance()->m_rectBG2 = LocalStrings::getInstance()->getThemeData("GCSTheme", "rectBG2");
}

QString LocalStrings::getThemeData( QString themeName, QString themeID)
{
       Q_UNUSED(themeName);
    for (int i=0; i < jsonThemeArray.size(); i++)
    {
        if(i!=1 && jsonThemeArray.size()>=1)
        {
            QJsonObject temp =  jsonThemeArray.at(i).toObject();
            QString x = temp.value("GCSTheme").toObject().value(themeID).toString();
            if(x == nullptr)
            {
                return  nullptr;
            }
            else
            {
                return x;
            }
        }
    }
    return  nullptr;
}
