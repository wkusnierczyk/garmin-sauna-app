import Toybox.Lang;


// What Sauna Demo answers for itself of source/Edition.mc, whose own answers are (:nodemo). It is
// Premium in everything else (design/design.md §20.2).
module Edition {

    // It records nothing: pause offers Resume and End, as Lite's.
    function records() as Boolean {
        return false;
    }

    // It is not worn in a sauna, so it says nothing of what the watch is rated for.
    function worn() as Boolean {
        return false;
    }

}
