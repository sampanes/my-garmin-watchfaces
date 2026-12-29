using Toybox.System;
using Toybox.WatchUi;

class WristDiaryDelegate extends WatchUi.BehaviorDelegate {
    var mView as WristDiaryView;

    function initialize(view as WristDiaryView) {
        BehaviorDelegate.initialize();
        mView = view;
    }

    // START is the one primary action, and it is taken from the key itself.
    // Up to 0.14.0 it was onSelect(), the "select" behavior, but a tap on a
    // touch screen is a select too: Garmin's BehaviorDelegate page gives the
    // behavior first refusal and calls onKey()/onTap() only when it returns
    // false. If the watch does that, a tap was START and the onTap() below
    // never ran; the FR265's save shows seven weeks without one petting,
    // which fits but does not prove it. With onSelect() left to its default,
    // the button and the tap arrive here apart whichever is asked first.
    function onKey(keyEvent as WatchUi.KeyEvent) {
        var key = keyEvent.getKey();
        var start = (key == WatchUi.KEY_ENTER);
        if (!start && (WatchUi has :KEY_START)) { start = (key == WatchUi.KEY_START); }
        if (!start) { return false; }
        mView.noteInput();
        if (mView.selectAction()) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        return true;
    }

    // A tap pets the friend, and on the cards where nothing can be lost it is
    // the main action too (the view's tapSelects). It never starts, ends or
    // saves a recording, so a sleeve or a palm cannot.
    function onTap(clickEvent as WatchUi.ClickEvent) {
        mView.noteInput();
        if (mView.tapAction()) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        return true;
    }

    // Touch and hold opens the debug card on a watch that pages by swiping.
    function onHold(clickEvent as WatchUi.ClickEvent) {
        mView.noteInput();
        mView.holdAction();
        return true;
    }

    function onBack() {
        mView.noteInput();
        if (!mView.backAction()) { return true; }
        // Home Back is the escape hatch. A failed compact save must never keep
        // the wearer inside the app.
        try {
            mView.stopFromBack();
        } catch (e) {
            System.println("FRIEND_STOP_ERROR," + e.getErrorMessage());
        }
        // The session is saved. If it earned something, the friend shows it
        // before Friend leaves; Back or START again, or 20 seconds, leaves.
        try {
            if (mView.beginExitReward()) { return true; }
        } catch (e2) {
            System.println("FRIEND_REWARD_ERROR," + e2.getErrorMessage());
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    function onNextPage() {
        mView.noteInput();
        mView.pageAction(1);
        return true;
    }

    function onPreviousPage() {
        mView.noteInput();
        mView.pageAction(-1);
        return true;
    }

    function onMenu() {
        mView.noteInput();
        mView.menuAction();
        return true;
    }
}
