"""Run with an Android build-tools directory on PATH. No private key needed."""
import hashlib, re, subprocess, sys, tempfile, zipfile
from pathlib import Path
apk = Path(sys.argv[1]).resolve()

def run(*args):
    return subprocess.check_output(args, text=True, errors='replace')

print('SHA256',hashlib.sha256(apk.read_bytes()).hexdigest(),apk.name,flush=True)
report = run('apksigner','verify','--verbose','--print-certs',apk)
for version in (2,3):
    assert re.search(rf'Verified using v{version} scheme .*: true',report), version
print('\n'.join(x for x in report.splitlines() if 'Verified using v' in x or 'certificate SHA-256' in x))
run('zipalign','-c','-P','16','4',apk)
print('zipalign: OK (16 KiB)')
badging=run('aapt2','dump','badging',apk)
print('\n'.join(x for x in badging.splitlines() if x.startswith(('package:', 'sdkVersion:', 'targetSdkVersion:', 'application-label-fa:', 'native-code:'))))
assert "name='com.mindfulfa.android'" in badging and "application-label:'MindfulFa'" in badging and "application-label-fa:'MindfulFa'" in badging
with zipfile.ZipFile(apk) as z, tempfile.TemporaryDirectory() as tmp:
    assert z.testzip() is None
    names=z.namelist()
    for abi in ['arm64-v8a','armeabi-v7a','x86_64']:
        for lib in ['libapp','libflutter','libsqlite3']:
            entry='lib/%s/%s.so' % (abi,lib)
            assert entry in names, entry
            path=z.extract(entry,tmp)
            for line in run('readelf','-lW',path).splitlines():
                if line.strip().startswith('LOAD'):
                    # 16 KiB Android devices require this alignment on 64-bit ABIs.
                    minimum = 4096 if abi == 'armeabi-v7a' else 16384
                    assert int(line.split()[-1],16) >= minimum, entry
    fonts=[x for x in names if '/Vazirmatn-' in x and x.endswith('.ttf')]
    assert len(fonts)==4
    shaders=[x for x in names if 'liquid_glass_widgets' in x and x.endswith('.frag')]
    assert shaders
    print('OK: 9 native libraries, 64-bit ELF segments aligned to >= 16 KiB,',len(fonts),'fonts,',len(shaders),'glass shaders')
    dex='\n'.join(run('dexdump',z.extract(path,tmp)) for path in names if re.fullmatch(r'classes\d*\.dex',path))
classes={key:val for key,val in re.findall(r"Class descriptor\s+: 'L([^;]+);'(.*?)(?=Class descriptor|\Z)",dex,re.S)}
fail=[]
for cls in ['androidx/work/impl/WorkDatabase_Impl','androidx/work/WorkManagerInitializer','androidx/startup/InitializationProvider','androidx/lifecycle/ProcessLifecycleInitializer','androidx/emoji2/text/EmojiCompatInitializer','androidx/profileinstaller/ProfileInstallerInitializer','com/mindful/android/MainActivity','com/mindful/android/workers/FlutterBgExecutionWorker']+['com/mindful/android/receivers/alarm/'+n+'Receiver$'+n+'Worker' for n in ['NotificationBatch','MidnightReset','BedtimeRoutine']]:
    sig='(Landroid/content/Context;Landroidx/work/WorkerParameters;)V' if cls.endswith('Worker') else '()V'
    ok=re.search(r"name\s+: '<init>'\s+type\s+: '"+re.escape(sig)+r"'\s+access\s+: [^\n]*PUBLIC",classes.get(cls,''))
    print('OK' if ok else 'MISSING',cls,'public constructor')
    if not ok:fail.append(cls)
if fail:sys.exit('Missing (or renamed) entry points: '+str(fail))
