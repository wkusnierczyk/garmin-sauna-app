import Toybox.Lang;


// Which edition this build behaves as. Every feature that differs between Lite and Premium asks
// Edition.isPremium(), and nothing else decides it (a Flow keeps the answer it was made with). Each build compiles one of the three
// declarations, the one its jungle's exclusions leave (a jungle that dropped an exclusion fails the
// build with a redefinition).
//
// What Premium adds (design/design.md §20.2) is in (:premium) declarations and premium/, which
// Lite's build leaves out; the development build has them, and they ask this to act as Lite's.
module Edition {

    (:lite)
    function isPremium() as Boolean {
        return false;
    }

    // (:store) too, so that the development build, which has (:premium) declarations, leaves it out.
    (:premium :store)
    function isPremium() as Boolean {
        return true;
    }

    // The development build's switch, a property declared in dev/resources-base alone, and set in
    // the settings menu on the watch (dev/source/Probe.mc). Anything but true, a missing key
    // included, is Lite.
    (:dev)
    function isPremium() as Boolean {
        return PropertyUtils.getBoolean(DEV_PREMIUM, false);
    }

    (:dev)
    const DEV_PREMIUM = "devPremium";

    // Sauna Demo (demo.jungle) is Premium in all of the above, and differs in two things more, which
    // it answers for itself (demo/source/Edition.mc).

    // Whether a session is recorded, and so saved or discarded (Flow.premium): wherever Premium is.
    (:nodemo)
    function records() as Boolean {
        return isPremium();
    }

    // Whether the watch is worn in a sauna, and so says first what it is rated for (Flow.NOTICE).
    (:nodemo)
    function worn() as Boolean {
        return true;
    }

}
