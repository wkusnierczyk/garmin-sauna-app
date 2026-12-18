using Toybox.Attention;

import Toybox.Lang;


// The vibrations (design/design.md §5.3, §7.1). The system leaves them out when the wearer has
// vibration off.
class Signals {

    function initialize() {
    }

    // On to another step or phase; a session started, ended or saved.
    function moved() as Void {
        play([new Attention.VibeProfile(100, 600)] as Array<Attention.VibeProfile>);
    }

    // The heart rate is high: again every few seconds while it is.
    function warning() as Void {
        play([
            new Attention.VibeProfile(100, 250),
            new Attention.VibeProfile(0, 120),
            new Attention.VibeProfile(100, 250),
            new Attention.VibeProfile(0, 120),
            new Attention.VibeProfile(100, 250)
        ] as Array<Attention.VibeProfile>);
    }

    private function play(profile as Array<Attention.VibeProfile>) as Void {
        if (Attention has :vibrate) {
            Attention.vibrate(profile);
        }
    }

}
