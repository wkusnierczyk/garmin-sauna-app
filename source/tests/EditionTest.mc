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
        if (name.equals("Sauna Dev") || name.equals("Sauna Beta")) {
            return true;    // the development build, sideloaded or as its store beta: its own switch decides
        }
        Test.assertEqual(Edition.isPremium(), name.equals("Sauna Premium"));
        return true;
    }

    // Lite has the first five programs and nothing of the recording's; Premium all ten (design/design.md
    // §20.2). The development build has everything Premium has, whichever its switch.
    (:test)
    function eachBuildHasItsEditionsPrograms(logger as Test.Logger) as Boolean {
        var name = Application.loadResource(Rez.Strings.AppName) as String;
        Test.assertEqual(BuiltIns.COUNT, name.equals("Sauna") ? 5 : 10);
        return true;
    }

}
