using Toybox.Test;

import Toybox.Lang;


// The recording through the system's own calls, which refuse a field that does not fit. What the
// file then holds is read back by tools/read-fit.py (docs/development.md). Not in Sauna Demo, which
// records nothing.
(:test :nodemo)
module ActivityRecorderTest {

    function seconds(recorder as Recorder, session as Session, heart as HeartRate, rate as Number, count as Number) as Void {
        for (var i = 0; i < count; i++) {
            heart.sample(rate);
            recorder.second(session, heart);
            if ((session.tick(heart, 150) & Session.MOVED) != 0) {
                recorder.lap(session);
            }
        }
    }

    (:test)
    function aProgramIsRecordedAndSaved(logger as Test.Logger) as Boolean {
        var program = new Program("b_löyly_with_an_id_longer_than_its_field", 1, "Test", [
            new Step(Kinds.HEAT, 90, 1, "Sauna", "", 86),
            new Step(Kinds.COLD, 30, 1, "Plunge with a name that is too long", "", 8),
            new Step(Kinds.REST, 60, 1, "Rest", "", null)
        ] as Array<Step>);
        var recorder = new ActivityRecorder(new Sensors()), session = new Session(program);
        var heart = new HeartRate(Zones.fromMax(190));
        recorder.begin(session, new Settings());
        seconds(recorder, session, heart, 160, 130);
        recorder.pause();
        recorder.resume();
        session.finish();
        Test.assert(recorder.save(session));
        Test.assertMessage(!recorder.save(session), "there is nothing left to save");
        return true;
    }

    (:test)
    function aDiscardedSessionLeavesRoomForTheNext(logger as Test.Logger) as Boolean {
        var recorder = new ActivityRecorder(new Sensors()), settings = new Settings();
        recorder.begin(new Session(null), settings);
        recorder.discard();
        settings.recordAs = Settings.CARDIO;
        settings.wear = Settings.STRAP;
        var session = new Session(null), heart = new HeartRate(Zones.fromMax(190));
        recorder.begin(session, settings);
        seconds(recorder, session, heart, 100, 5);
        session.advance();
        recorder.lap(session);
        session.finish();
        Test.assert(recorder.save(session));
        return true;
    }

    (:test)
    function theAmbientTemperatureIsTheStatedOne(logger as Test.Logger) as Boolean {
        var settings = new Settings(), session = new Session(null);
        settings.saunaTemp = 92;
        Test.assertEqual(ActivityRecorder.ambientOf(session, settings) as Object, 92);
        session.stepTime = 1;
        session.advance();
        Test.assertMessage(ActivityRecorder.ambientOf(session, settings) == null, "nothing is known of a tracked plunge");
        return true;
    }

    (:test)
    function aTextIsCutToItsBytes(logger as Test.Logger) as Boolean {
        Test.assertEqual(ActivityRecorder.clipped("Rest", 8), "Rest");
        Test.assertEqual(ActivityRecorder.clipped("wristband", 8), "wristba");
        Test.assertEqual(ActivityRecorder.clipped("Löyly", 6), "Löyl");
        return true;
    }

}
