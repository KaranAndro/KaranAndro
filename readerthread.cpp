#include "readerthread.h"
#include "myserialport.h"

ReaderThread *ReaderThread::m_readerthread=NULL;
ReaderThread::ReaderThread(QObject *parent):
    m_uiupdater(UIUpdater::getInstance())
{
    QThread::currentThread()->setPriority(QThread::HighPriority);

    m_readerthread = this;
    moveToThread(this);
    connectToDatabase();
//    createParameterTable();
//    connect(this,SIGNAL(progressBarHandler()),this,SLOT(updateProgressBarValue()));

}

void ReaderThread::setByteArray(QByteArray message)
{
    m_message = message;
}
void ReaderThread::run()
{
    if(!m_dbHandle.isOpen())
    {
//        connectToDatabase();
//        createHeartBeatTable();
//        createParameterTable();
//        createAttitudeTable();
//        createSystemStatusTable();
//        createGPSRawIntTable();
//        createBatteryStatusTable();
//        createVFRHUDTable();
//        createGlobalPositionTable();
    }


    }


//void ReaderThread::sendSignal(QString data)
//{
//    emit logSignal(data);
//}

void ReaderThread::connectToDatabase(){
//    if(!db.isOpen())
//    {
        m_dbHandle = QSqlDatabase::addDatabase( "QSQLITE" );
        m_dbHandle.setDatabaseName("readAeroGCS4.db");
        m_dbHandle.setConnectOptions("-DTHREADSAFE=2");
        if( !m_dbHandle.open() )
        {
            qDebug( "Failed to connect database" );

        }
        else
        {
        qDebug( "Connected to Database." );


        }
  //  }

}

void ReaderThread::createHeartBeatTable()
{
    if(m_dbHandle.open())
    {

        QSqlQuery query;
        query.prepare( "CREATE TABLE IF NOT EXISTS Heartbeat (ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL UNIQUE,"
                       "UUID VARCHAR(50) NOT NULL, Message_ID INTEGER NOT NULL, Message_Type VARCHAR(50),"
                       "Timestamp DATETIME NOT NULL DEFAULT (strftime('%Y-%m-%d %H:%M:%f', 'now', 'localtime')),"
                       "Custom_Mode INTEGER, Type SMALLINT, AutoPilot SMALLINT, Base_Mode SMALLINT,"
                       "System_Status SMALLINT, MAVLink_Version SMALLINT,"
                       "FOREIGN KEY(UUID) REFERENCES Device(UUID))");



        if( !query.exec())
            qDebug() << query.lastError();
        else
          qDebug() << "Heartbeat Table created!";

    }
}

void ReaderThread::insertheartBeat(int custom_mode,int mtype,int autopilot,int base_mode,int system_status,int mavlink_version)
{
    //m_mutex.lock();
    if(m_dbHandle.open())
    {

        //m_dbHandle.open();
      QSqlQuery query;
      query.prepare( "INSERT INTO Heartbeat (UUID, Message_ID, Message_Type, Custom_Mode, "
                            "Type, AutoPilot, Base_Mode, System_Status, MAVLink_Version) "
                            "VALUES ('PDRL123', 0, 'Heartbeat Message', :Custom_Mode, :Type, :AutoPilot,"
                            ":Base_Mode, :System_Status, :MAVLink_Version)" );

             query.bindValue(":Custom_Mode", custom_mode);
             query.bindValue(":Type", mtype);
             query.bindValue(":AutoPilot", autopilot);
             query.bindValue(":Base_Mode", base_mode);
             query.bindValue(":System_Status", system_status);
             query.bindValue(":MAVLink_Version", mavlink_version);

             qDebug() << "In Heartbeat table";
             if( !query.exec() )
             {
                qDebug() << query.lastError();
             }
             else
                {
                qDebug( "Heartbeat Record Inserted!" );
                }
    }
    //m_mutex.unlock();
}

bool ReaderThread::readHeartBeatFromDatabase(mavlink_heartbeat_t* msg)
{
   QSqlQuery query;
   if(!m_dbHandle.isOpen())
   {
       m_dbHandle.open();
       query.exec("SELECT * FROM Heartbeat ORDER BY ID DESC LIMIT 1");
       while (query.next()) {
               msg->custom_mode = query.value(5).toUInt();
               msg->type = (uint8_t)query.value(6).toInt();
               msg->autopilot = (uint8_t)query.value(7).toInt();
               msg->base_mode = (uint8_t)query.value(8).toInt();
               msg->system_status = (uint8_t)query.value(9).toInt();
               msg->mavlink_version = (uint8_t)query.value(10).toInt();

//               qDebug() << msg->custom_mode;
//               qDebug() << msg->type;
            }

    if( !query.exec() )
       {
         qDebug() << query.lastError();
         return false;
       }
       else
       {
           return true;
       }
   }

   else {
      return false;
   }
}

void ReaderThread::createParameterTable(){

    QSqlQuery query;
    if(m_dbHandle.open())
    {
        query.prepare( "CREATE TABLE IF NOT EXISTS Parameters (PARAM_ID varchar(50), PARAM_INDEX INTEGER, PARAM_VALUE Float, PARAM_COUNT INTEGER,"
                       "PARAM_TYPE INTEGER, Timestamp DATETIME NOT NULL DEFAULT (strftime('%Y-%m-%d %H:%M:%f', 'now', 'localtime')))");

        if( !query.exec())
            qDebug() << query.lastError();
        else
          qDebug() << "Parameters Table created!";
    }

}

void ReaderThread::loadIntoDatabase(char * param,int paramIndex,float paramValue,int paramCount,int paramType){
    //m_mutex.lock();
    QSqlQuery query;
        if(m_dbHandle.open())
        {
            //db.open();
            query.prepare( "INSERT INTO Parameters (PARAM_ID, PARAM_INDEX, PARAM_VALUE, PARAM_COUNT, "
                           "PARAM_TYPE) "
                           "VALUES (:PARAM_ID, :PARAM_INDEX, :PARAM_VALUE, :PARAM_COUNT, :PARAM_TYPE)" );
            query.addBindValue(param);
            query.addBindValue(paramIndex);
            query.addBindValue(paramValue);
            query.addBindValue(paramCount);
            query.addBindValue(paramType);
            if( !query.exec() )
            {
               qDebug() << query.lastError();
            }
            else
               {
               qDebug( "Parameter Record Inserted!" );
               }
        }
        //m_mutex.unlock();
}

/*--------------------Read Device Parameters From Database---------------------*/
void ReaderThread::readFromDatabase(QString param_ID)
{
    //m_mutex.lock();
     QSqlQuery query;
if(!m_dbHandle.isOpen())
      {
          m_dbHandle.open();
          // SECURITY FIX: Use prepared statement with bindValue to prevent SQL injection
          query.prepare("SELECT * FROM Parameters WHERE PARAM_ID = :param_id ORDER BY PARAM_ID, Timestamp DESC LIMIT 1");
          query.bindValue(":param_id", param_ID);
           if(query.exec())
             {
               while (query.next())
               {
                      ParamId = query.value(0).toString();
                      index = query.value(1).toInt();
                      value = query.value(2).toFloat();
                      count = query.value(3).toInt();
                      type = query.value(4).toInt();

                  }
             }
      }
     //m_mutex.unlock();
}

/*-----------------------Read Serial Port From Database-------------------------*/
void ReaderThread::readSerialPortFromDatabase(QString param_INDEX){
    //m_mutex.lock();
    QSqlQuery query;
if(!m_dbHandle.isOpen())
    {
        m_dbHandle.open();
        qDebug() << "Reading connected" ;
        // SECURITY FIX: Use prepared statement with bindValue to prevent SQL injection
        query.prepare("SELECT * from Parameters where PARAM_INDEX=:param_index");
        query.bindValue(":param_index", param_INDEX);
         if(query.exec())
           {
             while (query.next())
             {
                    ParamId = query.value(0).toString();
                    index = query.value(1).toInt();
                    value = query.value(2).toFloat();
                    count = query.value(3).toInt();
                    type = query.value(4).toInt();

                    qDebug() << ParamId << "ParamId";
                    qDebug() << index << "index";
                    qDebug() << value << "value";
                    qDebug() << count << "count";
                    qDebug() << type << "type";


               }
          }
    }
    //m_mutex.unlock();
}

/*--------------------------Get Device Paramters------------------------------*/
QString ReaderThread::getParamId()
{
    return ParamId;
}
int ReaderThread::getParamType()
{
    return  type;
}
int ReaderThread::getParamCount()
{
    return  count;
}
int ReaderThread::getParamIndex()
{
    return index;
}
float ReaderThread::getParamValue()
{
    return value;
}

void ReaderThread::createGPSRawIntTable(){
    if(m_dbHandle.open())
    {
        QSqlQuery query;
        query.prepare( "CREATE TABLE IF NOT EXISTS GPS_Raw (ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL UNIQUE,"
                       "UUID VARCHAR(50) NOT NULL, Message_ID INTEGER NOT NULL, Message_Type VARCHAR(50),"
                       "Timestamp DATETIME NOT NULL DEFAULT (strftime('%Y-%m-%d %H:%M:%f', 'now', 'localtime')),"
                       "Message_Timestamp BIGINT, Latitude REAL NOT NULL, Longitude REAL NOT NULL, Altitude REAL NOT NULL,"
                       "EPH INTEGER, EPV INTEGER, Velocity INTEGER NOT NULL, COG INTEGER, Fix_Type SMALLINT, Satellites_Visible SMALLINT,"
                       "Alt_Ellipsoid INTEGER, H_Acc INTEGER, V_Acc INTEGER, Velocity_Acc INTEGER, Hdg_Acc INTEGER,"
                       "FOREIGN KEY(UUID) REFERENCES Device(UUID))");


        if( !query.exec())
            qDebug() << query.lastError();
        else
          qDebug() << "GPSRawIntData Table created!";

    }
}

/*----------------------Insert GPS Data Into Database-----------------------*/
void ReaderThread::insertGPSRawInt(int lat,int lng,int alt,float velocity, unsigned char satellite){
    //m_mutex.lock();
    QSqlQuery query;
    if(m_dbHandle.isOpen())
    {
        //m_dbHandle.open();
        query.prepare( "INSERT INTO GPS_Raw (UUID, Message_ID, Message_Type,"
                       "Latitude, Longitude, Altitude, Velocity, Satellites_Visible) "
                       "VALUES ('PDRL123', 24, 'GPS Raw INT Message', :Latitude, :Longitude, "
                       ":Altitude, :Velocity, :Satellites_Visible)" );
        query.addBindValue(lat);
        query.addBindValue(lng);
        query.addBindValue(alt);
        query.addBindValue(velocity);
        query.addBindValue(satellite);
        if( !query.exec() )
        {
           qDebug() << query.lastError();
        }
        else
           {
           qDebug( "GPS Record Inserted!" );
           }
    }
    //m_mutex.unlock();
}

void ReaderThread::createSystemStatusTable()
{
   if(m_dbHandle.open())
    {
        QSqlQuery query;

        query.prepare( "CREATE TABLE IF NOT EXISTS System_Status (ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL UNIQUE,"
                       "UUID VARCHAR(50) NOT NULL, Message_ID INTEGER NOT NULL, Message_Type VARCHAR(50),"
                       "Timestamp DATETIME NOT NULL DEFAULT (strftime('%Y-%m-%d %H:%M:%f', 'now', 'localtime')),"
                       "On_Board_Control_Sensors_Present INTEGER, On_Board_Control_Sensors_Enabled INTEGER, On_Board_Control_Sensors_Health INTEGER,"
                       "Load INTEGER, Battery_Voltage INTEGER, Battery_Current INTEGER, Battery_Percentage INTEGER,"
                       "Comm_Drop_Rate INTEGER, Errors_In_Comm INTEGER, Errors_Count_1 INTEGER, Errors_Count_2 INTEGER, Errors_Count_3 INTEGER,"
                       "FOREIGN KEY(UUID) REFERENCES Device(UUID))");


        if( !query.exec() )
          qDebug() << query.lastError();
        else
          qDebug() << "System Status Table created!";
    }
}

void ReaderThread::insertStatusSystem(int load, int OBCSP, int OBCSE, int OBCSH)
{
    //m_mutex.lock();
    QSqlQuery query;
    if(m_dbHandle.open())
   {

       query.prepare( "INSERT INTO System_Status (UUID, Message_ID, Message_Type,"
                      "On_Board_Control_Sensors_Present, On_Board_Control_Sensors_Enabled,"
                      "On_Board_Control_Sensors_Health, Load) "
                      "VALUES ('PDRL123', 1, 'System Status Message', :On_Board_Control_Sensors_Present,"
                      ":On_Board_Control_Sensors_Enabled, :On_Board_Control_Sensors_Health, :Load)");

       query.bindValue(":On_Board_Control_Sensors_Present", OBCSP);
       query.bindValue(":On_Board_Control_Sensors_Enabled", OBCSE);
       query.bindValue(":On_Board_Control_Sensors_Health", OBCSH);
       query.bindValue(":Load", load);
       if( !query.exec() )
       {
          qDebug() << query.lastError();
       }
       else
          {
          qDebug( "System status Record Inserted!" );
          }
    }
    //m_mutex.unlock();
}


void ReaderThread::createAttitudeTable()
{

    if(m_dbHandle.open())
    {
          QSqlQuery query;
          query.prepare( "CREATE TABLE IF NOT EXISTS Attitude (ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL UNIQUE,"
                         "UUID VARCHAR(50) NOT NULL, Message_ID INTEGER NOT NULL, Message_Type VARCHAR(50),"
                         "Timestamp DATETIME NOT NULL DEFAULT (strftime('%Y-%m-%d %H:%M:%f', 'now', 'localtime')),"
                         "Message_Timestamp INTEGER, Roll REAL NOT NULL, Pitch REAL NOT NULL, Yaw REAL NOT NULL,"
                         "RollSpeed REAL, PitchSpeed REAL, YawSpeed REAL,"
                         "FOREIGN KEY(UUID) REFERENCES Device(UUID))");


        if( !query.exec() )
          qDebug() << query.lastError();
        else
          qDebug() << "Attitude Table created!";
    }

}

void ReaderThread::insertAttitude(float roll, float pitch, float yaw, float rollSpeed,
                                  float pitchSpeed, float yawSpeed)
{

    //m_mutex.lock();
   if(m_dbHandle.open())
    {

     QSqlQuery query;
       query.prepare( "INSERT INTO Attitude (UUID, Message_ID, Message_Type, "
                      "Roll, Pitch, Yaw, RollSpeed, PitchSpeed, YawSpeed) "
                      "VALUES ('PDRL788', '30', 'Attitude Message', :Roll, :Pitch, "
                      ":Yaw, :RollSpeed, :PitchSpeed, :YawSpeed)" );

       query.bindValue(":Roll", roll);
       query.bindValue(":Pitch", pitch);
       query.bindValue(":Yaw", yaw);
       query.bindValue(":RollSpeed", rollSpeed);
       query.bindValue(":PitchSpeed", pitchSpeed);
       query.bindValue(":YawSpeed", yawSpeed);

       if( !query.exec() )
       {
          qDebug() << query.lastError();
       }
       else
          {
          qDebug( "Attitude Record Inserted!" );
          }
   }
   //m_mutex.unlock();
}

/*------------------- Read Attitude Data From Database ------------------------*/
void ReaderThread::readAttitudeDataFromDatabase(mavlink_attitude_t* msg)
{
    //m_mutex.lock();
    QSqlQuery query;
    qDebug() << "Reading Attitude Data";
    if(!m_dbHandle.isOpen())
    {
        m_dbHandle.open();

        QString sql = "SELECT * FROM Attitude ORDER BY ID DESC LIMIT 1";

         if(query.exec(sql))
           {
             while (query.next())
             {
                    msg->roll = query.value(7).toFloat();
                    msg->pitch = query.value(8).toFloat();
                    msg->yaw = query.value(9).toFloat();
                    msg->rollspeed = query.value(10).toFloat();
                    msg->pitchspeed = query.value(11).toFloat();
                    msg->yawspeed = query.value(12).toFloat();

                    qDebug()<<" Attitude-Roll "<<msg->roll;
                    qDebug()<<" Attitude-Pitch "<<msg->pitch;
                    qDebug()<<" Attitude-Yaw "<<msg->yaw;
                    qDebug()<<" Attitude-Rollspeed "<<msg->rollspeed;
                    qDebug()<<" Attitude-Pitchspeed "<<msg->pitchspeed;
                    qDebug()<<" Attitude-Yawspeed "<<msg->yawspeed;
                }
           }
    }
    //m_mutex.unlock();
}


void ReaderThread::createBatteryStatusTable()
{
    QSqlQuery query;
    if(m_dbHandle.open())
    {
        query.prepare( "CREATE TABLE IF NOT EXISTS Battery_Status (ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL UNIQUE,"
                       "UUID VARCHAR(50) NOT NULL, Message_ID INTEGER NOT NULL, Message_Type VARCHAR(50),"
                       "Timestamp DATETIME NOT NULL DEFAULT (strftime('%Y-%m-%d %H:%M:%f', 'now', 'localtime')),"
                       "Battery_Temperature INTEGER, Battery_Voltage Unsigned short, Battery_Current INTEGER, Battery_Function SMALLINT,"
                       "Battery_Type SMALLINT, Battery_Remaining INTEGER, Time_Remaining INTEGER, Charge_State SMALLINT,"
                       "FOREIGN KEY(UUID) REFERENCES Device(UUID))");
        if( !query.exec() )
          qDebug() << query.lastError();
        else
          qDebug() << "Battery Status Table created!";
    }
}

void ReaderThread::insertBatteryStatus(short Batt_temp, unsigned short Batt_vtg, short Batt_current,
                                       int Batt_per, int time_remaining)
{
    //m_mutex.lock();
QSqlQuery query;
if(m_dbHandle.open())
{
   query.prepare( "INSERT INTO Battery_Status (UUID, Message_ID, Message_Type, Battery_Temperature, "
                   "Battery_Voltage, Battery_Current, Battery_Remaining, Time_Remaining) "
                   "VALUES ('PDRL123', '147', 'Battery Status Message', "
                   ":Battery_Temperature, :Battery_Voltage, :Battery_Current, "
                   " :Battery_Remaining, :Time_Remaining)" );
    query.bindValue(":Battery_Temperature", Batt_temp);
    query.bindValue(":Battery_Voltage", Batt_vtg);
    query.bindValue(":Battery_Current", Batt_current);
    query.bindValue(":Battery_Remaining", Batt_per);
    query.bindValue(":Time_Remaining", time_remaining);
    if( !query.exec() )
    {
       qDebug() << query.lastError();
    }
    else
       {
       qDebug( "Battery Status Record Inserted!" );
       }
}
    //m_mutex.unlock();
}

void ReaderThread::createVFRHUDTable()
{
    QSqlQuery query;
   if(m_dbHandle.open())
   {
       query.prepare( "CREATE TABLE IF NOT EXISTS VFRHUD (ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL UNIQUE,"
                      "UUID VARCHAR(50) NOT NULL, Message_ID INTEGER NOT NULL, Message_Type VARCHAR(50),"
                      "Timestamp DATETIME NOT NULL DEFAULT (strftime('%Y-%m-%d %H:%M:%f', 'now', 'localtime')),"
                      "AirSpeed REAL, GroundSpeed REAL, Altitude REAL, Climb REAL, Heading INTEGER, Throttle INTEGER,"
                      "FOREIGN KEY(UUID) REFERENCES Device(UUID))");

//        query.prepare( "CREATE TABLE IF NOT EXISTS VFRHUD (ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL UNIQUE, "
//                       "AirSpeed REAL, GroundSpeed REAL, Altitude REAL, Climb REAL, "
//                       "Heading INTEGER, Throttle INTEGER)");
        if( !query.exec() )
          qDebug() << query.lastError();
        else
          qDebug() << "VFR HUD Table created!";
}
}

/*--------------------- Inset VFR data ---------------------*/
void ReaderThread::insertVFRHUD(float airSpeed, float groundSpeed, float altitude, float climb,
                                int throttle, int heading)
{
    //m_mutex.lock();
    if(m_dbHandle.open())
    {
        QSqlQuery query;
        query.prepare( "INSERT INTO VFRHUD (UUID, Message_ID, Message_Type,"
                       "AirSpeed , GroundSpeed , Altitude , Climb , "
                       "Heading , Throttle )"
                       "VALUES ('PDRL123', '74', 'VFR HUD Message', :airSpeed, :groundSpeed, :altitude, :climb, "
                       ":heading, :throttle)");


             query.bindValue(":airSpeed", airSpeed);
             query.bindValue(":groundSpeed", groundSpeed);
             query.bindValue(":altitude", altitude);
             query.bindValue(":climb", climb);
             query.bindValue(":heading", heading);
             query.bindValue(":throttle", throttle);
             if( !query.exec() )
             {
                qDebug() << query.lastError();
             }
             else
                {
                qDebug( "VFR Record Inserted!" );
                }
    }
    //m_mutex.unlock();
}

void ReaderThread::createGlobalPositionTable()
{
    QSqlQuery query;
   if(m_dbHandle.open())
   {
       query.prepare( "CREATE TABLE IF NOT EXISTS Position_Target_Global (ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL UNIQUE,"
                      "UUID VARCHAR(50) NOT NULL, Message_ID INTEGER NOT NULL, Message_Type VARCHAR(50),"
                      "Timestamp DATETIME NOT NULL DEFAULT (strftime('%Y-%m-%d %H:%M:%f', 'now', 'localtime')),"
                      " X_Velocity INTEGER, Y_Velocity INTEGER, Z_Velocity INTEGER,"
                      "FOREIGN KEY(UUID) REFERENCES Device(UUID))");

//        query.prepare( "CREATE TABLE IF NOT EXISTS GlobalPosition (ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL UNIQUE, "
//                       "Vx INTEGER, Vy INTEGER, Vz INTEGER)");
        if( !query.exec() )
          qDebug() << query.lastError();
        else
          qDebug() << "Global Position Table created!";
}
}

/*----------------------Insert into Global Position Table---------------------*/
void ReaderThread::insertGlobalPosition(int vx, int vy, int vz)
{
    //m_mutex.lock();
    QSqlQuery query;
    if(m_dbHandle.open())
    {
        query.prepare( "INSERT INTO Position_Target_Global (UUID, Message_ID, Message_Type, Vx, Vy, Vz) "
                       "VALUES ('PDRL123', '33', 'Global position Message', :Vx, :Vy, :Vz)");

               query.bindValue(":Vx", vx);
               query.bindValue(":Vy", vy);
               query.bindValue(":Vz", vz);

               if( !query.exec() )
               {
                  qDebug() << query.lastError();
               }
               else
                  {
                  qDebug( "Global Position Record Inserted!" );
                  }
    }
    //m_mutex.unlock();
}

float ReaderThread::updateProgressBarValue()
{
    //qDebug()<< "progress value " << m_ProgressBarvalue;
    return  m_ProgressBarvalue ;
}
