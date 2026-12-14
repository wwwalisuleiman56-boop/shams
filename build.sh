set -e
mkdir -p www/fonts assets native/res/layout native/res/xml native/res/drawable
mv -f index.html manifest.webmanifest sw.js icon-192.png icon-512.png version.json www/
mv -f icon-only.png icon-foreground.png icon-background.png assets/
mv -f shams_widget.xml native/res/layout/; mv -f shams_widget_info.xml native/res/xml/; mv -f shams_widget_bg.xml native/res/drawable/
python3 gen_tones.py
: > www/fonts.css
npm i --no-save @fontsource/noto-kufi-arabic @fontsource/ibm-plex-sans-arabic @fontsource/almarai || true
AR='U+0600-06FF,U+200C-200E,U+2010-2011,U+FB50-FDFF,U+FE80-FEFC'
LA='U+0000-00FF,U+0131,U+0152-0153,U+2000-206F,U+20AC,U+2122'
for pair in "noto-kufi-arabic|Noto Kufi Arabic" "ibm-plex-sans-arabic|IBM Plex Sans Arabic" "almarai|Almarai"; do
  d=${pair%%|*}; n=${pair##*|}
  for w in 300 400 500 600 700; do for s in arabic latin; do
    f=node_modules/@fontsource/$d/files/$d-$s-$w-normal.woff2
    if [ -f "$f" ]; then
      cp "$f" www/fonts/
      if [ $s = arabic ]; then U=$AR; else U=$LA; fi
      echo "@font-face{font-family:'$n';font-weight:$w;font-display:swap;src:url(fonts/$d-$s-$w-normal.woff2) format('woff2');unicode-range:$U}" >> www/fonts.css
    fi
  done; done
done
npx cap add android
A=android/app/src/main
mkdir -p $A/java/com/shams/clock
cp -r native/res/* $A/res/
cp ShamsWidget.java $A/java/com/shams/clock/
python3 - <<'PY'
p='android/app/src/main/AndroidManifest.xml'; s=open(p,encoding='utf-8').read()
r='<receiver android:name=".ShamsWidget" android:exported="true"><intent-filter><action android:name="android.appwidget.action.APPWIDGET_UPDATE"/></intent-filter><meta-data android:name="android.appwidget.provider" android:resource="@xml/shams_widget_info"/></receiver>'
s=s.replace('</application>',r+'</application>',1)
perm='<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/><uses-permission android:name="android.permission.USE_EXACT_ALARM"/><uses-permission android:name="android.permission.POST_NOTIFICATIONS"/><uses-permission android:name="android.permission.VIBRATE"/><uses-permission android:name="android.permission.WAKE_LOCK"/>'
s=s.replace('<application',perm+'<application',1)
open(p,'w',encoding='utf-8').write(s)
PY
npx @capacitor/assets generate --android --iconBackgroundColor '#0F1226' --iconBackgroundColorDark '#0F1226' || true
npx cap sync android
cd android && chmod +x gradlew && ./gradlew assembleDebug
