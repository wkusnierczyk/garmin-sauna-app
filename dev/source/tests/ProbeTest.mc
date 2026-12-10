using Toybox.Test;

import Toybox.Lang;


(:test)
module ProbeTest {

    (:test)
    function aWatchAtRestDoesNotMove(logger as Test.Logger) as Boolean {
        var still = [0, 0, 0, 0] as Array<Number>, down = [-1000, -1000, -1000, -1000] as Array<Number>;
        Test.assertEqual(Probe.deviation(still, still, down) as Object, 0);
        var shaken = [-30, 30, -30, 30] as Array<Number>;
        Test.assertEqual(Probe.deviation(shaken, still, down) as Object, 30);
        Test.assert(Probe.deviation([] as Array<Number>, still, down) == null);
        return true;
    }

    (:test)
    function aLogLineLeavesAMissingReadingEmpty(logger as Test.Logger) as Boolean {
        Test.assertEqual(Probe.line([60, null, 71.25, 0] as Array<Number or Float or Null>), "60,,71.3,0");
        return true;
    }

}
