package com.mindful.android.fa.qa;

import android.app.Activity;
import android.os.Bundle;
import android.util.Log;
import android.view.View;
import android.widget.TextView;
import com.mindful.android.R;
import com.mindful.android.enums.*;
import com.mindful.android.models.RestrictionState;
import com.mindful.android.services.tracking.OverlayBuilder;
import com.mindful.android.utils.*;
import kotlin.Unit;

/** Standalone emulator-only harness; never included in the production application. */
public final class OverlaySmoke extends Activity {
    private static final String TAG = "OverlaySmoke";
    private static void check(boolean ok, String message) {
        if (!ok) throw new AssertionError(message);
        Log.i(TAG, "PASS: " + message);
    }
    private String text(View root, int id) {
        return ((TextView) root.findViewById(id)).getText().toString();
    }
    private View sheet(RestrictionType type) {
        boolean focus = type == RestrictionType.FOCUS;
        return OverlayBuilder.INSTANCE.buildFullScreenOverlay(getApplicationContext(),
            getPackageName(),new RestrictionState(type, "مطالعه", -1L,
                focus ? -1L : 3900L, focus ? -1L : 5400L, ReminderType.NONE),
            () -> Unit.INSTANCE, (n) -> Unit.INSTANCE);
    }
    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        try {
            getSharedPreferences("mindful_ui", MODE_PRIVATE).edit().clear().apply();
            check(getResources().getConfiguration().getLocales().get(0).getLanguage().equals("en"),"English system locale");
            AppLanguage lang = AppLanguage.INSTANCE;
            check(lang.isPersian(this),"Persian default without an Activity locale override");
            View view = sheet(RestrictionType.FOCUS);
            check(view.getLayoutDirection()==View.LAYOUT_DIRECTION_RTL,"RTL sheet");
            check(text(view,R.id.overlay_sheet_limit_type).equals("حالت تمرکز"),"focus heading");
            check(text(view,R.id.overlay_sheet_limit_info).contains("وقت تمرکز"),"focus message");
            check(text(view,R.id.overlay_sheet_btn_emergency).equals("اضطراری"),"emergency label");
            check(text(view,R.id.overlay_sheet_btn_close_app).startsWith("بستن "),"localized close action");
            check(text(view,R.id.overlay_sheet_made).equals("ساخته‌شده با ❤️"),"edition footer");
            check(text(view,R.id.overlay_sheet_quote).startsWith("«") && !text(view,R.id.overlay_sheet_quote_author).matches(".*[A-Za-z].*"),"Persian quote and author");
            for (RestrictionType type : RestrictionType.values()) {
                View v = sheet(type);
                check(text(v,R.id.overlay_sheet_limit_type).matches(".*[آ-ی].*") && !text(v,R.id.overlay_sheet_limit_info).matches(".*[A-Za-z].*"), "restriction: " + type);
                if (type == RestrictionType.APP_TIMER) {
                    check(text(v,R.id.overlay_sheet_limit_spent).equals("۱س ۵د") && text(v,R.id.overlay_sheet_limit_left).equals("۲۵د"),"localized elapsed and remaining time");
                }
            }
            View toast = OverlayBuilder.INSTANCE.buildToastOverlay(getApplicationContext(),getPackageName(),65);
            check(toast.getLayoutDirection()==View.LAYOUT_DIRECTION_RTL && text(toast,R.id.overlay_toast_screen_time).contains("۱س ۵د"),"RTL usage reminder");
            check(DateTimeUtils.INSTANCE.secondsToTimeStr(5276,true).contains("۰۱:۲۷:۵۶"),"notification time");
            lang.set(this,"en");
            View en = sheet(RestrictionType.FOCUS);
            check(en.getLayoutDirection()==View.LAYOUT_DIRECTION_LTR && text(en,R.id.overlay_sheet_btn_emergency).equals("Emergency"),"English opt-in");
            lang.set(this,"fa_IR");
            check(text(sheet(RestrictionType.FOCUS),R.id.overlay_sheet_btn_emergency).equals("اضطراری"),"switch back to Persian via fa_IR");
            ChannelInvite invite = ChannelInvite.INSTANCE;
            long day = 86400000L;
            check(invite.claim(this,day) && !invite.claim(this,day) && !invite.claim(this,15*day-1) && invite.claim(this,15*day),"one invite every 14 days");
            invite.hide(this);
            check(!invite.claim(this,500*day),"permanent dismissal");
            setContentView(view);
            view.post(() -> Log.i(TAG,"ALL PASSED"));
        } catch (Throwable e) {
            Log.e(TAG, "FAILED", e);
            TextView error=new TextView(this); error.setText(e.toString()); setContentView(error);
        }
    }
}
