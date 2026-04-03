#ifndef OBJTRACKERHLPR_H
#define OBJTRACKERHLPR_H
#include <QQmlEngine>
#include <QObject>
#include <QAbstractListModel>
#include <QList>
#include <QRect>
#include <QThread>
#include <QMutex>
#include <QMutexLocker>
#include <opencv2/opencv.hpp>
#include <opencv2/tracking.hpp>
#include <opencv2/highgui.hpp>
#include <chrono>
#include <thread>

typedef struct tracker_st{
    cv::Ptr<cv::Tracker> tracker;
    cv::Rect2d trackerBB;
    QRect roiResult;
    bool isDirty;
}tracker_st;

class ObjectTracker : public QThread
{
    Q_OBJECT
    QMutex mutex;
    cv::Mat currentFrame;
    QRect objectRect;
    static QList<tracker_st> trackerList;
    static bool newFrame;

public:

    explicit ObjectTracker(QObject *parent = nullptr);
    void addTracker(QRect bb,int index);
    void reinitTracker(QRect bb,int index);
    void removeTracker(int index);
    void run() override;

public slots:
    void setFrame(cv::Mat frame);
};

class TrackerRectangleModel : public QAbstractListModel
{
    Q_OBJECT
    ObjectTracker objTracker;
    QRect videoViewArea;
public:

    Q_PROPERTY(QList<bool> trackingStatus MEMBER m_trackingStatus NOTIFY updateTrackingStatus)

    explicit TrackerRectangleModel(QObject *parent = nullptr);

    static TrackerRectangleModel* instance;
    static TrackerRectangleModel* getInstance(){
        if(instance == nullptr)
            instance = new TrackerRectangleModel();
        return instance;
    }
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}


    // Roles for the data model
    enum {
        XRole = Qt::UserRole + 1,
        YRole,
        WidthRole,
        HeightRole,
        IsTracking
    };

    // QAbstractListModel overrides
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    bool setData(const QModelIndex &index, const QVariant &value, int role) override;
    QHash<int, QByteArray> roleNames() const override;

    // Public methods to modify the model
    Q_INVOKABLE void setVideoViewArea(QRect rectangle);
    Q_INVOKABLE void addRectangle(QRect rectangle);
    Q_INVOKABLE int rectCount(){return rectangles.count();}
    Q_INVOKABLE void setRecProperty(int index,QRect rec);
    Q_INVOKABLE void startTracking(int index);

    void updateResult(int index,QRect rec, bool success = true);
    void setFrame(cv::Mat frame);
signals:
    void updateFrame(cv::Mat frame);
    void updateTrackingStatus();
private:
    QList<QRect> rectangles;
    QList<bool> isTracking;
    QList<bool> m_trackingStatus;
};


#endif // OBJTRACKERHLPR_H
