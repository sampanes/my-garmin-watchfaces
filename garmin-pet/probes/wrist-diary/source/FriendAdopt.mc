using Toybox.Lang;

// Written by scripts/friend-adopt.ps1; do not edit. The committed copy adopts
// nobody. A build made with `build-friend.ps1 -Adopt <pet.json>` carries one
// saved friend here: the 32 numbers of an export's FRIEND_PET line. Friend
// takes it in only when the watch holds no friend of its own (FriendPet.adopt),
// so the normal build installed after it changes nothing.
function friendAdoptPet() as Lang.Array<Lang.Number> {
    return [] as Lang.Array<Lang.Number>;
}

// The belly emblem to bring along, or -1 to leave the watch's own.
function friendAdoptEmblem() as Lang.Number {
    return -1;
}
