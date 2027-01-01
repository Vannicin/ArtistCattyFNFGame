import funkin.options.type.TextOption;
import funkin.backend.scripting.ModSubState;

function postCreate() {
    tree[0].add(new TextOption("ArtistCatty", "Equipo y comunidad de ArtistCatty", " >", function() {
        openSubState(new ModSubState("ArtistCattyCredits"));
    }));
}
