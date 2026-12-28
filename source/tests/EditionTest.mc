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
        Test.assertEqual(Edition.isPremium(), name.equals("Sauna Premium") || name.equals("Sauna Demo"));
        Test.assertEqualMessage(Edition.records(), name.equals("Sauna Premium"), "Sauna Demo records nothing");
        Test.assertEqualMessage(Edition.worn(), !name.equals("Sauna Demo"), "nor is it worn in a sauna");
        return true;
    }

    // Lite has the first five programs and nothing of the recording's; Premium all ten (design/design.md
    // §20.2), and so does Sauna Demo. The development build has everything Premium has, whichever its
    // switch.
    (:test)
    function eachBuildHasItsEditionsPrograms(logger as Test.Logger) as Boolean {
        var name = Application.loadResource(Rez.Strings.AppName) as String;
        Test.assertEqual(BuiltIns.COUNT, name.equals("Sauna") ? 5 : 10);
        return true;
    }

}
