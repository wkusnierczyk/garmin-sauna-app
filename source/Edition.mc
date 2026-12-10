import Toybox.Lang;


// Which edition this build behaves as. Every feature that differs between Lite and Premium asks
// Edition.isPremium(), and nothing else decides it. Each build compiles one of the three
// declarations, the one its jungle's exclusions leave (a jungle that dropped an exclusion fails the
// build with a redefinition).
//
// Nothing asks yet: what Premium adds is not decided (design/design.md §21).
module Edition {

    (:lite)
    function isPremium() as Boolean {
        return false;
    }

    (:premium)
    function isPremium() as Boolean {
        return true;
    }

    // The development build's switch, a property declared in dev/resources-base alone. Anything but
    // true, a missing key included, is Lite.
    (:dev)
    function isPremium() as Boolean {
        return PropertyUtils.getBoolean(DEV_PREMIUM, false);
    }

    (:dev)
    const DEV_PREMIUM = "devPremium";

}
