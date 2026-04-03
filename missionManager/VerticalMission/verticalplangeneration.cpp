#include "verticalplangeneration.h"
#include "mainwindowglobalcontext.h"

VerticalPlanGeneration::VerticalPlanGeneration(QObject *parent) : QObject(parent)
{

}
VerticalPlanGeneration* VerticalPlanGeneration::m_instance;

VerticalPlanGeneration* VerticalPlanGeneration::getInstance()
{
    if (VerticalPlanGeneration::m_instance == nullptr)
    {
        VerticalPlanGeneration::m_instance = new VerticalPlanGeneration(nullptr);
    }

    return VerticalPlanGeneration::m_instance;
}

/*************************************************************************************************************
 * @brief               Generate a vertical plan from given maximum altitude and no. of waypoints
 * @date                16/09/2020
 * @author              Sujata Sirsat
 * @param               QGeoCoordinate coord, double maxAltitude, int numberOfWaypoints , QString speed
 * @return              none
**************************************************************************************************************/
void VerticalPlanGeneration::generateVericalPlan(QGeoCoordinate coord, double maxAltitude, int numberOfWaypoints, QString speed) {
    double calcMissionAlt = 0;
    m_maxScaleAlt = maxAltitude;
    m_noOfWp = numberOfWaypoints;
    QList<MyListItem> verticalList = MainWindowGlobalContext::getInstance()->model.myList;
    MainWindowGlobalContext::getInstance()->model.clearDataMarkers();
    MainWindowGlobalContext::getInstance()->controller.clearGeoPath();

    if (verticalList.isEmpty()) {
        // Handling case when myList is empty
        for (int i = 0; i < numberOfWaypoints; ++i) {
            calcMissionAlt = maxAltitude / numberOfWaypoints;
            calcMissionAlt += MainWindowGlobalContext::getInstance()->model.getAltitudeFromList(i - 1);

            // Add default asset with zero values
            MainWindowGlobalContext::getInstance()->model.addAsset(coord,
                                                                   QString::number(calcMissionAlt, 'f', 2),
                                                                   speed, "VerticalMission",
                                                                   "0", "0", "0", "0", "0", "0","0");

            MainWindowGlobalContext::getInstance()->controller.addGeoCoordinates(coord);
        }
    } else {
        // Handling case when myList is not empty
        for (int i = 0; i < numberOfWaypoints; ++i) {
            calcMissionAlt = maxAltitude / numberOfWaypoints;
            calcMissionAlt += MainWindowGlobalContext::getInstance()->model.getAltitudeFromList(i - 1);

            // Add asset from the populated list
            MyListItem listItem = verticalList.value(i); // Assuming MyListItem contains necessary data
            MainWindowGlobalContext::getInstance()->model.addAsset(coord,
                                                                   QString::number(calcMissionAlt, 'f', 2),
                                                                   speed, "VerticalMission",
                                                                   listItem.getGimbalPitch(),
                                                                   listItem.getGimbalYaw(),
                                                                   listItem.getGimbalRoll(),
                                                                   listItem.getDoDelay(),
                                                                   0,
                                                                   listItem.getCameraAction(),0);

            MainWindowGlobalContext::getInstance()->controller.addGeoCoordinates(coord);
        }
    }
SettingsHandler::getInstance()->setFlightAltitude(MainWindowGlobalContext::getInstance()->model.getAltitudeFromList(0));
}
/*************************************************************************************************************
 * @brief               This function will return the maximum altitude of vertical plannig mission
 * @date                16/09/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              double
**************************************************************************************************************/
double VerticalPlanGeneration :: getMaximumScaleAltitude()
{
    return m_maxScaleAlt;
}
int VerticalPlanGeneration :: getWpNumber()
{
    return m_noOfWp;
}

void VerticalPlanGeneration :: setWpNumber(int wpCount)
{
     m_noOfWp = wpCount;
}

/*************************************************************************************************************
 * @brief               This function will return the maximum altitude of vertical plannig mission in meter
 * @date                16/09/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              double
**************************************************************************************************************/

double VerticalPlanGeneration :: getMaximumScaleAltitudeInMeters()
{
    int altUnit = SettingsHandler::getInstance()->getDistanceUnit();
    if(altUnit == 0)
    {
        return  m_maxScaleAlt;
    }
    if(altUnit == 1)
    {
        return (SettingsHandler::getInstance()->convertFeetsIntoMeters(m_maxScaleAlt));
    }
    return m_maxScaleAlt;
}

/*************************************************************************************************************
 * @brief               This function will set the maximum scale altitude of vertical plannig mission
 * @date                16/09/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              none
**************************************************************************************************************/
void VerticalPlanGeneration :: setMaximumScaleAltitude(double maxScaleAlt)
{
    m_maxScaleAlt = maxScaleAlt;
}

/*************************************************************************************************************
 * @brief               This function will set the vertical planning flag
 * @date                16/09/2020
 * @author              Sujata Sirsat
 * @param               int
 * @return              none
**************************************************************************************************************/
void VerticalPlanGeneration :: setVerticalPlanFlag(int verticalPlanFlag)
{
    m_verticalPlanFlag = verticalPlanFlag;
}


/*************************************************************************************************************
 * @brief               This function will return the vertical planning flag status
 * @date                16/09/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              int
**************************************************************************************************************/
int VerticalPlanGeneration :: getVerticalPlanFlag()
{
    return m_verticalPlanFlag;
}

void VerticalPlanGeneration :: generateFenceForVrticalMission(double margin){

    double updatedCircularHeading = 0;
    double circularHeading = 0;
    QGeoCoordinate calcCoord;
    QGeoCoordinate homeCoord = SettingsHandler::getInstance()->homeLatLong();
    double coordCnt = 6;
    circularHeading = (360/ coordCnt);

    MainWindowGlobalContext::getInstance()->geoFenceList.clearGeoFenceData();
 for(int i=0; i<coordCnt+1; i++){
        calcCoord = MissionHelper::getInstance()->calcDestinationGeocoordFromHeading(homeCoord,margin,updatedCircularHeading);
        updatedCircularHeading += circularHeading ;
        MainWindowGlobalContext::getInstance()->geoFenceList.addGeoFenceAsset(calcCoord, "10", "4", "coord");
        MainWindowGlobalContext::getInstance()->controller.addGeofenceCoordinates(calcCoord);
    }
}
