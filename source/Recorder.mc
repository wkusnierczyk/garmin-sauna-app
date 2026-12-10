import Toybox.Lang;


// What a session leaves in Garmin Connect. This one leaves nothing: the watch's is
// ActivityRecorder, and this is the tests' and the capture build's.
class Recorder {

    function initialize() {
    }

    // A new session, its first lap being this one.
    function begin(session as Session, settings as Settings) as Void {
    }

    // The timer stops, and goes on.
    function pause() as Void {
    }

    function resume() as Void {
    }

    // A second is about to be counted.
    function second(session as Session, heart as HeartRate) as Void {
    }

    // The session moved on to another step or phase.
    function lap(session as Session) as Void {
    }

    // Whether it was saved. The session has finished.
    function save(session as Session) as Boolean {
        return true;
    }

    function discard() as Void {
    }

}
