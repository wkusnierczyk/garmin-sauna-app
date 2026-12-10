import Toybox.Lang;


// The values select steps through on the watch, for each setting (source/SettingsMenu.mc).
module Steps {

    // A row's values: from least to most in steps of by, with zero before them where it has a
    // meaning of its own (the maximum heart rate: the profile's).
    function after(value as Number, least as Number, most as Number, by as Number, zero as Boolean) as Number {
        if (value < least) {
            return least;
        }
        // A value set on the phone may lie between two steps: on to the one after it.
        var next = least + ((value - least) / by + 1) * by;
        return next <= most ? next : (zero ? 0 : least);
    }

}
