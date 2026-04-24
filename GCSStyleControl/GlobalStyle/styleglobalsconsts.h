#ifndef STYLE_H
#define STYLE_H

#include <QObject>
#include <QtDebug>
#include <QQmlProperty>
#include <QQuickItem>
#include <QQmlProperty>
#include <QQuickItem>
#include <QFileInfo>
#include <QFile>

class StyleGlobalConsts : public QObject{
    Q_OBJECT
    explicit StyleGlobalConsts(QObject *parent = nullptr);
public:

    static StyleGlobalConsts *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    typedef  enum{
#ifdef __android__
        LARGE_1 = 28,
        LARGE_2 = 26,
        LARGE_3 = 24,
        LARGE_4 = 22,
        MEDIUM_1 = 20,
        MEDIUM_2 = 18,
        MEDIUM_3 = 17,
        MEDIUM_4 = 16,
        SMALL_1 = 15,
        SMALL_2 = 14,
        SMALL_3 = 12,
        SMALL_4 = 11,
        TINY_1 = 10,
        TINY_2 = 9,
        TINY_3 = 8,
        TINY_4 = 6
#else
        LARGE_1 = 28,
        LARGE_2 = 26,
        LARGE_3 = 24,
        LARGE_4 = 19,
        MEDIUM_1 = 20,
        MEDIUM_2 = 18,
        MEDIUM_3 = 17,
        MEDIUM_4 = 16,
        SMALL_1 = 15,
        SMALL_2 = 14,
        SMALL_5 = 12,
        SMALL_3 = 10,
        SMALL_4 = 11,
        TINY_1 = 10,
        TINY_2 = 9,
        TINY_3 = 8,
        TINY_4 = 6
#endif
    } NewAeroGCS_Fonts;
    Q_ENUM(NewAeroGCS_Fonts)

    Q_INVOKABLE int windowHeight();
    Q_INVOKABLE int windowWidth();
    Q_INVOKABLE double getAspectFactor();
    Q_INVOKABLE double getRectWidth();
    Q_INVOKABLE double getRectHeight();
    Q_INVOKABLE double getVehicleDetailsRectWidth();
    Q_INVOKABLE double getVehicleDetailsRectHeight();
    Q_INVOKABLE double getSwitchWidth();
    Q_INVOKABLE double getSwitchHeight();
    Q_INVOKABLE double getSwitchRadius();

    Q_INVOKABLE double defaultButtonWidth();
    Q_INVOKABLE double defaultButtonHeight();
    Q_INVOKABLE double defaultButtonRadius();
    Q_INVOKABLE double updateButtonWidth();
    Q_INVOKABLE double updateButtonHeight();
    Q_INVOKABLE double rpaSettingsTextEditRadius();
    Q_INVOKABLE double rpaSettingsTextEditWidth();
    Q_INVOKABLE double rpaSettingsTextEditHeight();
    Q_INVOKABLE double getRatio();
    Q_INVOKABLE double getAspectRatio();
    Q_INVOKABLE double getMarginRatio();
    Q_INVOKABLE   int getScreenHeaderPixelSize();
    Q_INVOKABLE   int getTextEditPixelSize();
    Q_INVOKABLE   int getButtonPixelSize();
    Q_INVOKABLE   int getTextEditLabelPixelSize();
    Q_INVOKABLE   int getRPASettingsLabelPixelSize();
    Q_INVOKABLE   int getSmallLabelPixelSize();
    Q_INVOKABLE   int getTinyLabelPixelSize();
    Q_INVOKABLE   int getConnectedLabelPixelSize();
    Q_INVOKABLE   int getMinMaxLabelPixelSize();
    Q_INVOKABLE   int getMainLabelPixelSixe();
    Q_INVOKABLE   int getNavbarHeadingPixelSize();
    Q_INVOKABLE   int getMessageBoxTextPixelSize();

    Q_INVOKABLE   int getCameraScrollViewHeight();
    Q_INVOKABLE   int getSerialParamScrollViewHeight();
    Q_INVOKABLE   int getBatteryFailsafeScrollViewHeight();
    Q_INVOKABLE   int getReturnToLaunchScrollViewHeight();
    Q_INVOKABLE   int getGeofenceScrollViewHeight();
    Q_INVOKABLE   int getFailsafeTriggerScrollViewHeight();
    Q_INVOKABLE   int getArmingChecksScrollViewHeight();
    Q_INVOKABLE   int getGeneralSettingsScrollViewHeight();
    Q_INVOKABLE   int getFlightModesScrollViewHeight();
    Q_INVOKABLE   int getRCCalibrationScrollViewHeight();
    Q_INVOKABLE   int getFlowSettingScrollViewHeight();
    Q_INVOKABLE   int getHerelinkSettingsScrollViewHeight();
    Q_INVOKABLE   int getAboutTextPixelSize();


    Q_INVOKABLE   bool isCoBrand();
    Q_INVOKABLE   bool limitAltitude();
    Q_INVOKABLE   bool frameLock();
    Q_INVOKABLE   bool paramLock();
    Q_INVOKABLE   double customAltitude();
    Q_INVOKABLE   double customSpeed();

    Q_INVOKABLE   inline QString blueColor(){return m_getThemeColor;}
    Q_INVOKABLE   inline QString whiteColor(){return m_whiteColor;}
    Q_INVOKABLE   inline QString greenColor() {return m_greenColor;}
    Q_INVOKABLE   inline QString blackColor() {return m_getTextPrimaryColor;}
    Q_INVOKABLE   inline QString lightGrayColor() {return m_lightGrayColor;}
    Q_INVOKABLE   inline QString parrotGreenColor() {return m_parrotGreenColor;}
    Q_INVOKABLE   inline QString darkGrayColor() {return m_getTextSecondaryColor;}
    Q_INVOKABLE   inline QString redColor() {return m_redColor;}

    Q_INVOKABLE   inline QString getLockedParamIDColor(){return m_lockedParamIdColor;}
    Q_INVOKABLE   inline QString getTransparentcolor(){return m_transparentcolor;}
    Q_INVOKABLE   inline QString getButtonBorderColor(){return m_buttonBorderColor;}
    Q_INVOKABLE   inline QString getSepratorColor(){return m_separatorColor;}
    Q_INVOKABLE   inline QString getBlackTransparentColor(){return m_blackTransparentColor;}
    Q_INVOKABLE   inline QString getSepratorRectangleColor(){return m_seperatorRectColor;}
    Q_INVOKABLE   inline QString getGenericTextBoxColor(){return m_genericTextBoxColor;}
    Q_INVOKABLE   inline QString getGenericTextMapBoxColor(){return m_genericTextMapboxColor;}
    Q_INVOKABLE   inline QString getGenericTextMapActivColor(){return m_genericTextMapActivColor;}
    Q_INVOKABLE   inline QString getHeadToTargetWpColor(){return m_headToTargetWpColor;}
    Q_INVOKABLE   inline QString getHeadToActiveWpColor(){return m_headToActiveWpColor;}
    Q_INVOKABLE   inline QString getSystLogtxtInptColor(){return m_systLogtxtInptColor;}
    Q_INVOKABLE   inline QString getGenricMapTxtColor(){return m_genricMapTxtColor;}
    Q_INVOKABLE   inline QString getGenericProgresBarColor(){return m_genericProgresBarColor;}
    Q_INVOKABLE   inline QString getMapPolygonColor(){return m_mapPolygonColor;}
    Q_INVOKABLE   inline QString getMapPolygonBrdrColor(){return m_mapPolygonBrdrColor;}
    Q_INVOKABLE   inline QString getShpDefaultColor(){return m_shpDefaultColor;}
    Q_INVOKABLE   inline QString getJoyDeadBndClr(){return m_joyDeadBndClr;}
    Q_INVOKABLE   inline QString getHrLinkDeadBndClr(){return m_hrLinkDeadBndClr;}
    Q_INVOKABLE   inline QString getHrLinkBarClr(){return m_hrLinkBarClr;}
    Q_INVOKABLE   inline QString getHrLinkBoderClr(){return m_hrLinkBoderClr;}
    Q_INVOKABLE   inline QString getAttitudeWigtGrad(){return m_attitudeWigtGrad;}
    Q_INVOKABLE   inline QString getAttitudeGroundGrad(){return m_attitudeGroundGrad;}
    Q_INVOKABLE   inline QString getAttitudeGrdGradint(){return m_attitudeGrdGradint;}
    Q_INVOKABLE   inline QString getPitchDialClr(){return m_pitchDialClr;}
    Q_INVOKABLE   inline QString getAttitudeBorderRecClr(){return m_attitudeBorderRecClr;}
    Q_INVOKABLE   inline QString getFenceDelegteClr(){return m_fenceDelegteClr;}
    Q_INVOKABLE   inline QString getRallyDelegteClr(){return m_rallyDelegteClr;}
    Q_INVOKABLE   inline QString getAreaListSepClr(){return m_areaListSepClr;}
    Q_INVOKABLE   inline QString getOffineMapClr(){return m_offineMapClr;}
    Q_INVOKABLE   inline QString getBuildTypClr(){return m_buildTypClr;}
    Q_INVOKABLE   inline QString getHomeLocMrkrClr(){return m_homeLocMrkrClr;}
    Q_INVOKABLE   inline QString getNavbrGradClr(){return m_navbrGradClr;}
    Q_INVOKABLE   inline QString getNavbarGradColor(){return m_navbarGradColor;}
    Q_INVOKABLE   inline QString getMapBoundryColor(){return m_mapBoundryColor;}
    Q_INVOKABLE   inline QString getOfflinnColor(){return m_offlinnColor;}
    Q_INVOKABLE   inline QString getImprtDialogClr(){return m_imprtDialogClr;}
    Q_INVOKABLE   inline QString getCmpassSeprtrClr(){return m_cmpassSeprtrClr;}
    Q_INVOKABLE   inline QString getWyPtnPolyClr(){return m_wyPtnPolyClr;}
    Q_INVOKABLE   inline QString getCamrSepClr(){return m_camrSepClr;}
    Q_INVOKABLE   inline QString getMapItmClr(){return m_mapItmClr;}
    Q_INVOKABLE   inline QString getGPSVeloClr(){return m_gpsVelocClr;}
    Q_INVOKABLE   inline QString getProgressBarColor(){return m_progressBarColor;}
    Q_INVOKABLE   inline QString getMsgBoxColor(){return m_msgBoxColor;}
    Q_INVOKABLE   inline QString getPgressBarBckRecColor(){return m_pgressBarBckRecColor;}
    Q_INVOKABLE   inline QString getSliderBckGrdColor(){return m_sliderBckGrdColor;}

    Q_INVOKABLE   inline QString getThemeColor() {return m_themeColor;}
    Q_INVOKABLE   inline QString getGenericComponentColor() {return m_genericCompColor;}
    Q_INVOKABLE   inline QString getBackgroundPrimaryColor() {return m_backgroundPrimaryColor;}
    Q_INVOKABLE   inline QString getBackgroundSecondaryColor() {return m_backgroundSecondaryColor;}
    Q_INVOKABLE   inline QString getTransparentColor() { return m_transparentColor;}
    Q_INVOKABLE   inline QString getSolidButtonTextColor() { return m_solidButtonTextColor;}
    Q_INVOKABLE   inline QString getButtonHoverColor() { return m_buttonHoverColor;}
    Q_INVOKABLE   inline QString getDisableButtonColor(){return m_disableButtonColor;}
    Q_INVOKABLE   inline QString getButtonTextColor() { return m_buttonTextColor;}
    Q_INVOKABLE   inline QString getTextPrimaryColor() { return m_textPrimaryColor;}
    Q_INVOKABLE   inline QString getTextSecondaryColor() { return m_textSecondaryColor;}
    Q_INVOKABLE   inline QString getThemeAssetPath() { return m_themeAssetPath;}
    Q_INVOKABLE   inline QString getAssetPath() { return "/Assets/";}
    Q_INVOKABLE   inline QString getFlightLogsHeaderTextColor(){return m_flightLogsHeaderTextColor;}
    Q_INVOKABLE   inline QString getRectThemeColor() {return m_rectThemeColor;}

    Q_INVOKABLE   inline QString getTextFieldDisable() { return m_textFieldDisableColor;}
    Q_INVOKABLE   inline QString getDropshadowColor() {return m_dropShadowColor;}
    Q_INVOKABLE   inline int getDropshadowHorizontalOffset() {return m_dropshadowHorizontalOffset;}
    Q_INVOKABLE   inline int getDropshadowVerticalOffset() {return m_dropshadowVerticalOffset;}
    Q_INVOKABLE   inline int getDropshadowRadius() {return m_dropshadowRadius;}
    Q_INVOKABLE   inline int getDropshadowSamples() {return m_dropshadowSamples;}

    Q_INVOKABLE   inline QString getRectBG1() {return m_rectBG1;}
    Q_INVOKABLE   inline QString getRectBG2() {return m_rectBG2;}

    Q_INVOKABLE   inline QString getBackgroundNavbarColor() {return m_backgroundNavbarColor;}
    Q_INVOKABLE  inline QString getTabbarSelectionColor(){return m_tabbarSelectionColor;}
    Q_INVOKABLE  inline QString getTabbarSelectedTxtColor(){return m_tabbarSelectedTxtColor;}
    Q_INVOKABLE   inline QString getGenericTextColor(){return m_genericTextColor;}
    Q_INVOKABLE   inline QString getSliderBackColr() {return m_sliderBackColor;}
    Q_INVOKABLE   inline QString dialogBackgroundColor(){return m_dialogBackgroundColor;}
    Q_INVOKABLE   inline QString gradientLightGrayColor(){return m_gradientLightGrayColor;}
    Q_INVOKABLE   inline QString gradientGrayColor(){return m_gradientGrayColor;}
    Q_INVOKABLE   inline QString gradientDarkBlueColor(){return m_gradientDarkBlueColor;}
    Q_INVOKABLE   inline QString getNavigationBackgroundColor(){return m_navigationBackGroundColor;}










    bool      m_oem = false;
    bool      m_cobrand = true;
    bool      alt_limit = true;   // false to remove altitude and speed limit
    bool      frm_lock = false;   // false to enable airframe
    bool      param_lock = true;  // true to  lock parameters
    double    custom_alt = 1000;  // set Custom Altitude input limit
    double    custom_speed = 20; // set Custom speed input limit



    QString m_dropShadowColor;
    QString m_themeColor;
    QString m_backgroundPrimaryColor;
    QString m_backgroundSecondaryColor;
    QString m_transparentColor;
    QString m_solidButtonTextColor;
    QString m_buttonHoverColor;
    QString m_buttonTextColor;
    QString m_disableButtonColor;
    QString m_genericCompColor;


    QString m_textFieldDisableColor;
    QString m_textPrimaryColor ;
    QString m_textSecondaryColor;
    QString m_themeAssetPath;

    QString m_rectBG1;
    QString m_rectBG2;
    QString m_backgroundNavbarColor = "#303930";


    int m_dropshadowHorizontalOffset = 2;
    int m_dropshadowVerticalOffset = 2;
    int m_dropshadowRadius = 5;
    int m_dropshadowSamples = 10;

private:
    static StyleGlobalConsts *m_instance;
    int m_windowWidth;
    int m_windowHeight;
    double m_aspectRatio;

    double m_rectWidth;
    double m_rectHeight;

    double m_vehicleDetailsRectWidth;
    double m_vehicleDetailsRectHeight;

    double m_switchWidth;
    double m_switchHeight;
    double m_switchRadius;

    double m_defaultButtonWidth;
    double m_defaultButtonHeight;
    double m_defaultButtonRadius;
    double m_updateButtonWidth;
    double m_updateButtonHeight;

    double m_rpaSettingsTextEditRadius;
    double m_rpaSettingsTextEditWidth;
    double m_rpaSettingsTextEditHeight;

    int m_textEditPixelSize;
    int m_ButtonPixelSize;
    int m_textEditLabelPixelSize;
    int m_rpaSettingsLabelPixelSize;
    int m_smallLabelPixelSize;
    int m_connectedLabelPixelSize;
    int m_minMaxLabelPixelSize;
    int m_mainLabelPixelSize;
    int m_navbarHeadingPixelSize;
    int m_messageBoxTextPixelSize;

    int m_cameraScrollViewHeight;
    int m_serialParamScrollViewHeight;
    int m_batteryFailsafeScrollViewHeight;
    int m_returnToLaunchScrollViewHeight;
    int m_geofenceScrollViewHeight;
    int m_failsafeTriggerScrollViewHeight;
    int m_armingChecksScrollViewHeight;
    int m_generalSettingsScrollViewHeight;
    int m_flightModesScrollViewHeight;
    int m_rcCalibrationScrollViewHeight;
    int m_flowsettingScrollViewHeight;
    int m_herelinkSettingsScrollViewHeight;
    QString m_navigationBackGroundColor = "#172116";
    QString m_tabbarSelectionColor="#ECECEC";
    QString m_tabbarSelectedTxtColor = "#FCFCFC";
    QString m_sliderBackColor = "#DADADA";
    QString m_dialogBackgroundColor = "#313131";
    QString m_gradientLightGrayColor = "#E6EAFF";
    QString m_gradientGrayColor = "FEFFFF";
    QString m_genericTextColor = "BFBFBF";
    QString m_gradientDarkBlueColor = "4299FF";
    QString m_getThemeColor="#48B0E5";
    QString m_whiteColor="#FFFFFF";
    QString m_greenColor = "#26A69A";
    QString m_getTextPrimaryColor = "#000000";
    QString m_lightGrayColor = "#EDEEF3";
    QString m_parrotGreenColor = "#0FD80B";
    QString m_getTextSecondaryColor = "#666666";
    QString m_redColor = "#E93F1A";
    QString m_flightLogsBackgroundColor = "#f5f6f8";
    QString m_flightLogsReportsRectColor = "#EBEFF2";
    QString m_flightLogsDropShadowColor = "#EDEEF3";
    QString m_flightLogsButtonPaletteColor = "#48B0E5";
    QString m_flightLogsHeaderTextColor = "#3c3c3c";
    QString m_flightLogsReportHeaderTextColor =  "#efefef";
    QString m_flightLogsReportsTextColor = "#666666";
    QString m_lockedParamIdColor= "#999999";
    QString m_transparentcolor= "#000000";
    QString m_buttonBorderColor= "#D5D5D5";
    QString m_separatorColor= "#4E4E4E";
    QString m_blackTransparentColor= "#BF111C11";
    QString m_seperatorRectColor= "#3C3C3C";
    QString m_genericTextBoxColor= "#4F6305";
    QString m_genericTextMapboxColor="#A3BF40";
    QString m_genericTextMapActivColor="#668205";
    QString m_headToTargetWpColor="#004CA6";
    QString m_headToActiveWpColor="#DD53FF";
    QString m_systLogtxtInptColor="#A7A7A7";
    QString m_genricMapTxtColor="#7CC63F";
    QString m_genericProgresBarColor="#77B753";
    QString m_mapPolygonColor = "#da5546";
    QString m_mapPolygonBrdrColor = "#330a0a";
    QString m_shpDefaultColor = "#46a2da";
    QString m_joyDeadBndClr = "#8c161a";
    QString m_hrLinkDeadBndClr = "#2889CF";
    QString m_hrLinkBarClr = "#d4d4d4";
    QString m_hrLinkBoderClr = "#8a8a8a";
    QString m_attitudeWigtGrad = "#9dcaf5";
    QString m_attitudeGroundGrad = "#0db835";
    QString m_attitudeGrdGradint = "#432c39";
    QString m_pitchDialClr = "#00000000";
    QString m_attitudeBorderRecClr = "#2b5969";
    QString m_fenceDelegteClr = "#AD2427";
    QString m_rallyDelegteClr = "#9c4690";
    QString m_areaListSepClr = "#5a5e66";
    QString m_offineMapClr = "#212529";
    QString m_buildTypClr = "#C70009";
    QString m_homeLocMrkrClr ="#7ced68";
    QString m_navbrGradClr = "#5E0d9e0d";
    QString m_navbarGradColor = "#5Ed61500";
    QString m_mapBoundryColor = "#1f4d7ebd";
    QString m_offlinnColor = "#8c8c8c";
    QString m_imprtDialogClr = "#5e3232";
    QString m_cmpassSeprtrClr = "#CECECE";
    QString m_wyPtnPolyClr = "#6AC9FF";
    QString m_camrSepClr = "#FF8200";
    QString m_mapItmClr = "#D40000";
    QString m_gpsVelocClr = "#50FF0000";
    QString m_progressBarColor= "#4D654E";
    QString m_msgBoxColor= "#BFBFBF";
    QString m_pgressBarBckRecColor= "#75714A";
    QString m_sliderBckGrdColor = "#909B91";
    QString m_rectThemeColor ="#9D9D9D";
public:

    double m_aspectFactor = 1;

    Q_INVOKABLE	double getPt_1();
    Q_INVOKABLE	double getPt_2();
    Q_INVOKABLE	double getPt_3();
    Q_INVOKABLE	double getPt_4();
    Q_INVOKABLE	double getPt_5();
    Q_INVOKABLE	double getPt_6();
    Q_INVOKABLE	double getPt_7();
    Q_INVOKABLE	double getPt_8();
    Q_INVOKABLE	double getPt_9();
    Q_INVOKABLE	double getPt_10();
    Q_INVOKABLE	double getPt_11();
    Q_INVOKABLE	double getPt_12();
    Q_INVOKABLE	double getPt_13();
    Q_INVOKABLE	double getPt_14();
    Q_INVOKABLE	double getPt_15();
    Q_INVOKABLE	double getPt_16();
    Q_INVOKABLE	double getPt_17();
    Q_INVOKABLE	double getPt_18();
    Q_INVOKABLE	double getPt_19();
    Q_INVOKABLE	double getPt_20();
    Q_INVOKABLE	double getPt_21();
    Q_INVOKABLE	double getPt_22();
    Q_INVOKABLE	double getPt_23();
    Q_INVOKABLE	double getPt_24();
    Q_INVOKABLE	double getPt_25();
    Q_INVOKABLE	double getPt_26();
    Q_INVOKABLE	double getPt_27();
    Q_INVOKABLE	double getPt_28();
    Q_INVOKABLE	double getPt_29();
    Q_INVOKABLE	double getPt_30();
    Q_INVOKABLE	double getPt_31();
    Q_INVOKABLE	double getPt_32();
    Q_INVOKABLE	double getPt_33();
    Q_INVOKABLE	double getPt_34();
    Q_INVOKABLE	double getPt_35();
    Q_INVOKABLE	double getPt_36();
    Q_INVOKABLE	double getPt_37();
    Q_INVOKABLE	double getPt_38();
    Q_INVOKABLE	double getPt_39();
    Q_INVOKABLE	double getPt_40();
    Q_INVOKABLE	double getPt_41();
    Q_INVOKABLE	double getPt_42();
    Q_INVOKABLE	double getPt_43();
    Q_INVOKABLE	double getPt_44();
    Q_INVOKABLE	double getPt_45();
    Q_INVOKABLE	double getPt_46();
    Q_INVOKABLE	double getPt_47();
    Q_INVOKABLE	double getPt_48();
    Q_INVOKABLE	double getPt_49();
    Q_INVOKABLE	double getPt_50();
    Q_INVOKABLE	double getPt_51();
    Q_INVOKABLE	double getPt_52();
    Q_INVOKABLE	double getPt_53();
    Q_INVOKABLE	double getPt_54();
    Q_INVOKABLE	double getPt_55();
    Q_INVOKABLE	double getPt_56();
    Q_INVOKABLE	double getPt_57();
    Q_INVOKABLE	double getPt_58();
    Q_INVOKABLE	double getPt_59();
    Q_INVOKABLE	double getPt_60();
    Q_INVOKABLE	double getPt_61();
    Q_INVOKABLE	double getPt_62();
    Q_INVOKABLE	double getPt_63();
    Q_INVOKABLE	double getPt_64();
    Q_INVOKABLE	double getPt_65();
    Q_INVOKABLE	double getPt_66();
    Q_INVOKABLE	double getPt_67();
    Q_INVOKABLE	double getPt_68();
    Q_INVOKABLE	double getPt_69();
    Q_INVOKABLE	double getPt_70();
    Q_INVOKABLE	double getPt_71();
    Q_INVOKABLE	double getPt_72();
    Q_INVOKABLE	double getPt_73();
    Q_INVOKABLE	double getPt_74();
    Q_INVOKABLE	double getPt_75();
    Q_INVOKABLE	double getPt_76();
    Q_INVOKABLE	double getPt_77();
    Q_INVOKABLE	double getPt_78();
    Q_INVOKABLE	double getPt_79();
    Q_INVOKABLE	double getPt_80();
    Q_INVOKABLE	double getPt_81();
    Q_INVOKABLE	double getPt_82();
    Q_INVOKABLE	double getPt_83();
    Q_INVOKABLE	double getPt_84();
    Q_INVOKABLE	double getPt_85();
    Q_INVOKABLE	double getPt_86();
    Q_INVOKABLE	double getPt_87();
    Q_INVOKABLE	double getPt_88();
    Q_INVOKABLE	double getPt_89();
    Q_INVOKABLE	double getPt_90();
    Q_INVOKABLE	double getPt_91();
    Q_INVOKABLE	double getPt_92();
    Q_INVOKABLE	double getPt_93();
    Q_INVOKABLE	double getPt_94();
    Q_INVOKABLE	double getPt_95();
    Q_INVOKABLE	double getPt_96();
    Q_INVOKABLE	double getPt_97();
    Q_INVOKABLE	double getPt_98();
    Q_INVOKABLE	double getPt_99();
    Q_INVOKABLE	double getPt_100();
    Q_INVOKABLE double  getPt_Custome(double ptVal);
    Q_INVOKABLE double  getPt_Custome(double ptValAndroid, double ptValDesktop);

protected:
};

#endif // STYLE_H
