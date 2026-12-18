using Toybox.Test;

import Toybox.Application;
import Toybox.Lang;


// Each build behaves as the edition it is named for: a jungle that excludes the wrong annotation
// still builds.
(:test)
module EditionTest {

    (:test)
    function theEditionIsTheOneTheBuildIsNamedFor(logger as Test.Logger) as Boolean {
        var name = Application.loadResource(Rez.Strings.AppName) as String;
        if (name.equals("Sauna Dev")) {
            return true;    // its own switch decides
        }
        Test.assertEqual(Edition.isPremium(), name.equals("Sauna Premium"));
        return true;
    }

}
