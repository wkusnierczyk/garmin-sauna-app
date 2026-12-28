import Toybox.Lang;


// Sauna Demo's rows on the watch, in the place of Premium's (source/SettingsMenu.mc, (:nodemo)):
// Premium's less Watch, since it reads no strap, and Record as, since it records nothing (the watch
// simulator's shownRows). Its phone settings leave out the same two (make check-manifests).
module SettingsMenu {

    const HIDDEN = ["wear", "recordAs"] as Array<String>;

    function rows() as Array<[String, ResourceId]> {
        var all = premiumRows(), out = [] as Array<[String, ResourceId]>;
        for (var i = 0; i < all.size(); i++) {
            if (HIDDEN.indexOf(all[i][0]) < 0) {
                out.add(all[i]);
            }
        }
        return out;
    }

}
