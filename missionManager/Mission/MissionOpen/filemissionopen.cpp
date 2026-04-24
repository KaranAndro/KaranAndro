#include "filemissionopen.h"

FileMissionOpen* FileMissionOpen::m_fileOpen=NULL;



FileMissionOpen *FileMissionOpen::getInstance()
{
        if(m_fileOpen== NULL)
        {
            m_fileOpen = new FileMissionOpen;

        }
        return  m_fileOpen;
}
