#include "objtrackerhlpr.h"
#include "VideoStreaming/VideoManager.h"
#define ALLOW_ONLY_ONE_MARKER 1

TrackerRectangleModel* TrackerRectangleModel::instance = nullptr;

int mapDims(int x,int in_min,int in_max,int out_min,int out_max)
{
    x = std::max(std::min(x, in_max), in_min);
    return (int)(out_min + (x - in_min) * (out_max - out_min) / (in_max - in_min));
}

TrackerRectangleModel::TrackerRectangleModel(QObject *parent)
    : QAbstractListModel(parent)
{
    connect(this,SIGNAL(updateFrame(cv::Mat frame)),this,SLOT(setFrame(cv::Mat frame)));
}

int TrackerRectangleModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid())
        return 0;

    return rectangles.count();
}

QVariant TrackerRectangleModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() >= rectangles.count())
        return QVariant();

    const QRect &rectangle = rectangles[index.row()];

    switch (role) {
    case XRole:
        return rectangle.x();
    case YRole:
        return rectangle.y();
    case WidthRole:
        return rectangle.width();
    case HeightRole:
        return rectangle.height();
    case IsTracking:
        return m_trackingStatus[index.row()];
        break;
    default:
        return QVariant();
    }
}

bool TrackerRectangleModel::setData(const QModelIndex &index, const QVariant &value, int role)
{
    if (!index.isValid() || index.row() >= rectangles.count())
        return false;

    QRect &rectangle = rectangles[index.row()];

    switch (role) {
    case XRole:
        rectangle.setX(value.toDouble());
        break;
    case YRole:
        rectangle.setY(value.toDouble());
        break;
    case WidthRole:
        rectangle.setWidth(value.toDouble());
        break;
    case HeightRole:
        rectangle.setHeight(value.toDouble());
        break;
    case IsTracking:
        m_trackingStatus[index.row()] = value.toBool();
        break;
    default:
        return false;
    }

    // Emit the dataChanged signal to notify views about the updated data
    emit dataChanged(index, index, QVector<int>() << role);

    return true;
}

void TrackerRectangleModel::setRecProperty(int index,QRect rec)
{
    if (index < 0 || index >= rectangles.count())
        return;
    isTracking[index] = false;
    // Update the properties of the rectangle at the specified index
    rectangles[index] = rec;

    // Emit the dataChanged signal to notify views about the updated data
    emit dataChanged(createIndex(index, index), createIndex(index, index), QVector<int>() << XRole << YRole << WidthRole << HeightRole << IsTracking);

}

void TrackerRectangleModel::updateResult(int index,QRect rec, bool success)
{
    m_trackingStatus[index] = success;
    if (index < 0 || index >= rectangles.count() || (isTracking[index] == false))
        return;
    if(success)
    {
        QSize videSize = VideoManager::getInstance()->videoSize();
        int x = mapDims(rec.x(),0,videSize.width(),videoViewArea.x(),videoViewArea.width());
        int y = mapDims(rec.y(),0,videSize.height(),videoViewArea.y(),videoViewArea.height());
        int w = mapDims(rec.width(),0,videSize.width(),videoViewArea.x(),videoViewArea.width());
        int h = mapDims(rec.height(),0,videSize.height(),videoViewArea.y(),videoViewArea.height());
        // Update the properties of the rectangle at the specified index
        rectangles[index].setRect(x,y,w,h);

        // Emit the dataChanged signal to notify views about the updated data
        emit dataChanged(createIndex(index, index), createIndex(index, index), QVector<int>() << XRole << YRole << WidthRole << HeightRole << IsTracking);
        return;
    }

    // Emit the dataChanged signal to notify views about the updated data
    emit dataChanged(createIndex(index, index), createIndex(index, index), QVector<int>() << IsTracking);
}

QHash<int, QByteArray> TrackerRectangleModel::roleNames() const
{
    QHash<int, QByteArray> roles;
    roles[XRole] = "x";
    roles[YRole] = "y";
    roles[WidthRole] = "width";
    roles[HeightRole] = "height";
    roles[IsTracking] = "tracking";
    return roles;
}

void TrackerRectangleModel::setVideoViewArea(QRect vidArea)
{
    videoViewArea = vidArea;
}

void TrackerRectangleModel::addRectangle(QRect rectangle)
{
    isTracking.append(false);
#if ALLOW_ONLY_ONE_MARKER
    if(rectangles.count() == 0)
    {
        beginInsertRows(QModelIndex(), rectangles.count(), rectangles.count());
        rectangles.append(rectangle);
        m_trackingStatus.append(true);
        endInsertRows();
        emit dataChanged(index(rectangles.count() - 1, 0), index(rectangles.count() - 1, 0), QVector<int>() << XRole << YRole << WidthRole << HeightRole << IsTracking);
        objTracker.start(QThread::HighPriority);
        return;
    }
    rectangles[0] = rectangle;
    emit dataChanged(index(0, 0), index(0, 0), QVector<int>() << XRole << YRole << WidthRole << HeightRole << IsTracking);
    return;
#endif
    beginInsertRows(QModelIndex(), rectangles.count(), rectangles.count());
    rectangles.append(rectangle);
    m_trackingStatus.append(true);
    endInsertRows();
    emit dataChanged(index(rectangles.count() - 1, 0), index(rectangles.count() - 1, 0), QVector<int>() << XRole << YRole << WidthRole << HeightRole << IsTracking);
}

void TrackerRectangleModel::setFrame(cv::Mat frame)
{
    objTracker.setFrame(frame);
}

void TrackerRectangleModel::startTracking(int index)
{
    QSize videSize = VideoManager::getInstance()->videoSize();
    int x = mapDims(rectangles[index].x(),videoViewArea.x(),videoViewArea.width(),0,videSize.width());
    int y = mapDims(rectangles[index].y(),videoViewArea.y(),videoViewArea.height(),0,videSize.height());
    int w = mapDims(rectangles[index].width(),videoViewArea.x(),videoViewArea.width(),0,videSize.width());
    int h = mapDims(rectangles[index].height(),videoViewArea.y(),videoViewArea.height(),0,videSize.height());
    if(w<10)
        w = 10;
    if(h<10)
        h=10;
    //qDebug() << "Map rec : " << QRect(x,y,w,h);
    objTracker.addTracker(QRect(x,y,w,h),index);
    isTracking[index] = true;
}

QList<tracker_st> ObjectTracker::trackerList;
bool ObjectTracker::newFrame = false;

ObjectTracker::ObjectTracker(QObject *parent)
{

}

void ObjectTracker::addTracker(QRect bb,int index)
{
    QMutexLocker locker(&mutex);
    if(trackerList.count() <= index)
    {
        // QMutexLocker locker(&mutex);
        cv::Rect2d roi(bb.x(), bb.y(), bb.width(), bb.height());
        // Create a KCF tracker
        tracker_st tracker;
        tracker.trackerBB = roi;
        tracker.roiResult = bb;
        tracker.isDirty = true;
        trackerList.append(tracker);
    }
    else
        reinitTracker(bb,index);
}

void ObjectTracker::reinitTracker(QRect bb,int index)
{
    cv::Rect2d roi(bb.x(), bb.y(), bb.width(), bb.height());
    trackerList[index].trackerBB = roi;
    trackerList[index].roiResult = bb;
    trackerList[index].isDirty = true;
}

void ObjectTracker::removeTracker(int index)
{
    trackerList[index].tracker->clear();
    trackerList.removeAt(index);
}

void ObjectTracker::run()
{
    const double targetFrameInterval = 1.0 / 35.0;  // Target frame duration for 30 fps

    while (!isInterruptionRequested())
    {
        auto start = std::chrono::high_resolution_clock::now();
        if (newFrame)
        {
            QMutexLocker locker(&mutex);
            cv::Mat frame = currentFrame.clone();
            // Update each tracker with the new frame
            for (int i = 0; i < trackerList.count(); ++i) {
                if(trackerList[i].isDirty == true)
                {
                    trackerList[i].tracker.release();
                    // cv::TrackerCSRT::Params params;

                    // // Fine-tune parameters for better accuracy
                    // params.use_hog = true; // Use Histogram of Oriented Gradients (HOG) features
                    // params.use_color_names = true; // Use color names features
                    // params.use_gray = true; // Use gray-level features
                    // params.use_rgb = false; // Disable RGB features if your target's color is not significant
                    // params.window_function = "hann"; // Hann window for stable tracking
                    // params.kaiser_alpha = 3.75;
                    // params.template_size = 300; // Adjust template size for accuracy
                    // params.padding = 10.0; // Increase the padding size for a wider search area
                    trackerList[i].tracker = cv::TrackerCSRT::create();

                    trackerList[i].tracker->init(frame, trackerList[i].trackerBB);
                    trackerList[i].isDirty = false;
                }
                cv::Rect2d resBB;
                bool success = trackerList[i].tracker->update(frame, resBB);                
                trackerList[i].roiResult.setRect(resBB.x,resBB.y,resBB.width,resBB.height);

                // Draw the bounding box on the frame
                if (success) {
                    TrackerRectangleModel::getInstance()->updateResult(i,trackerList[i].roiResult);
                    // cv::rectangle(frame, resBB, cv::Scalar(0, 255, 0), 2);
                }
                else
                {
                    TrackerRectangleModel::getInstance()->updateResult(i,trackerList[i].roiResult,false);
                }
                // else {
                //     // cv::putText(frame, "Tracking failure detected", cv::Point(100, 80), cv::FONT_HERSHEY_SIMPLEX, 0.75, cv::Scalar(0, 0, 255), 2);
                // }
                // cv::imshow("Imf",frame);
                // cv::waitKey(1);
            }
            newFrame = false;
            // Calculate the elapsed time and sleep if necessary to achieve 30 fps
            auto end = std::chrono::high_resolution_clock::now();
            std::chrono::duration<double, std::milli> elapsed = end - start;
            int sleepTime = targetFrameInterval - static_cast<int>(elapsed.count());
            if (sleepTime > 0) {
                msleep(sleepTime);
            }
        }
    }
}

void ObjectTracker::setFrame(cv::Mat frame)
{
    if(frame.empty())
        return;
    if(!newFrame)
    {
        currentFrame = frame.clone();
        newFrame = true;
    }
}


