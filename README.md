
 =========================================================================================================================================

**Cobrand-OEM Build Procedure **

Change m_cobrand  =  true in StyleGlobalConsts.h file. 

Replace oem.png in asset folder. 

Replace oem_splash_screen.png in GCSDarkTheme(light theme) and HellaGCSTheme(dark theme). 

Uncomment DEFINES += ENABLE_OEM_BUILD flag from NewUIAeroGCS.pro file. 

=========================================================================================================================================

**Whitelabel-OEM Build Procedure **
 
Uncomment DEFINES += ENABLE_OEM_BUILD flag from  NewUIAeroGCS.pro file. 

Repalce gcs_logo.png with whitelabel user logo in GCSDarkTheme(light theme) and HellaGCSTheme(dark theme). 

Replace gcs_splash_screen.png with whitelabel user splash screen. 

LocalString.json  changes as follow: 

Replace gcs_title value with whitelabel user name. 

Replace vanillaGCS  value with whitelabel user name. 

Replace copyright_pdrl value with whitelabel user copyright. 

  assetDownloader/assetdownloader.cpp changes: 

Ex.    QString str ="{\"gcs_title\":\"Whitelabel_company_name\",\"copyright\":\" Whitelabel_company_copyright\",\"website\":\"Whitelabel_website_string\",\"drone_utility_title\":\"qwe\"}"; 


Change workspace name AeroGCSWorkspace to Workspace in overall project. 

If messageTitle value not form LocalString.json then replace with Whitelabel_company_name in overall project. 

Add limit for altitude = 120 in every flight planning.  

In AeroGCS.exe.manifest file change AeroGcs.AeroGcs to whitelabel_company_name. 

In android_herelink/AndroidManifest.xml file change org.qtproject.AeroGCS to org.qtproject. whitelabel_company_name. 

In android_herelink/res/drawable-hdpi/icon.png file change PDRL logo to WhiteLable_company_logo. 

In android_skydroid/AndroidManifest.xml file change AeroGcs.AeroGcs to whitelabel_company_name. 

In android_skydroid/res/drawable-hdpi/icon.png file change PDRL logo to WhiteLable_company_logo. 

In android_skydroid/src/org/pdrl/aerogcs/AeroGCSActivity.java file org.qtproject.AeroGCS.R to org.qtproject. WhiteLable_company_logo.R. 

============================================================================================================================================
