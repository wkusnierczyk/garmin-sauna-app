import Toybox.Lang;


// What a session leaves in Garmin Connect. This one leaves nothing: it is Lite's, which records no
// activity (design/design.md §13.1), and the tests' and the capture build's. Premium's is
// ActivityRecorder, in premium/source.
class Recorder {

    function initialize() {
    }

    // A new session, its first lap being this one. Whether the recording started.
    function begin(session as Session, settings as Settings) as Boolean {
        return true;
    }

    // The timer stops, and goes on.
    function pause() as Void {
    }

    // Whether it did.
    function resume() as Boolean {
        return true;
    }

    // A second is about to be counted.
    function second(session as Session, heart as HeartRate) as Void {
    }

    // The session moved on to another step or phase, and a lap ended.
    function lap(session as Session) as Void {
    }

    // What the lap under way says has changed: the settings, or the phase, when the one before it
    // was left in its first second and so leaves no lap.
    function describe(session as Session, settings as Settings) as Void {
    }

    // Whether it was saved; if not, it is kept, and may be tried again. The session has finished.
    function save(session as Session) as Boolean {
        return true;
    }

    function discard() as Void {
    }

}
