# Release signature

`apksigner verify --print-certs -v travel-planner-1.0.0+1-arm64-v8a.apk`:

```
Verified using v1 scheme (JAR signing): false
Verified using v2 scheme (APK Signature Scheme v2): true
Verified using v3 scheme (APK Signature Scheme v3): false
Verified using v3.1 scheme (APK Signature Scheme v3.1): false
Verified using v4 scheme (APK Signature Scheme v4): false
Signer #1 certificate DN: CN=Zhangirkhan Askarbek, OU=Students, O=KBTU, L=Almaty, ST=Almaty, C=KZ
Signer #1 certificate SHA-256 digest: 94c1745832209072008d0bbc1b840ee42701d5daf3965a8e886a27e6a6153aca
Signer #1 public key SHA-256 digest: 07e03025dcea8eafaf4f9ab52c48980c4a36405d440d63cd0edbbc3d4666fffe
```

`keytool -printcert -jarfile` prints "Not a signed jar file" here: the APK is signed
with APK Signature Scheme v2 only (minSdk is high enough), so apksigner is the tool
that reads it. My name and KBTU, not "Android Debug".

The key (`upload-keystore.jks`) and `android/key.properties` are gitignored and were
never committed:
`git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing.
