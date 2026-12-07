# Build & release — procés canònic (Android / Play Store)

> Document operatiu. **Qualsevol sessió que generi un AAB ha de seguir aquests
> passos exactament.** S'ha escrit perquè cap build futura torni a ometre les
> credencials ni repeteixi un `versionCode` (els dos errors que ja han passat).
> No conté cap clau ni secret.

---

## 0. TL;DR (la comanda que no s'ha d'oblidar)

```bash
flutter build appbundle --release \
  --dart-define-from-file="$HOME/.config/entertain/local.json"
```

⚠️ **Sense `--dart-define-from-file` l'AAB es construeix SENSE credencials.**
`SUPABASE_URL` i `SUPABASE_ANON_KEY` queden buides → `Env.hasSupabase == false`
→ l'app **no connecta** i mostra **"Invalid API key"**. Un AAB així és inservible
i, si s'ha pujat, **gasta un `versionCode`** (que ja no es pot reutilitzar). No
construeixis mai l'AAB de release sense aquest flag.

---

## 1. Fitxer de dart-defines (credencials)

Les credencials **mai** són al repositori. Viuen en un JSON fora del codi,
injectat en temps de compilació via `--dart-define-from-file` i llegit per
[lib/config/env.dart](../lib/config/env.dart) (`String.fromEnvironment`).

- **Ruta canònica:** `~/.config/entertain/local.json` (és a dir
  `$HOME/.config/entertain/local.json`).
- **Gitignored / fora del repo.** Alternativa admesa: `env/local.json` (també
  ignorada), però la ubicació activa és la de `~/.config`.
- **Claus que conté:** `SUPABASE_URL` i `SUPABASE_ANON_KEY` (l'`anon public`,
  **mai** el `service_role`).
- **Plantilla documentada:** [env/local.example.json](../env/local.example.json)
  (mostra l'estructura sense valors reals).

Comprovació ràpida (sense exposar valors):

```bash
python3 -c "import json;d=json.load(open('$HOME/.config/entertain/local.json'));\
print('keys:', sorted(d.keys()), '| url:', bool(d.get('SUPABASE_URL')), \
'| anon:', bool(d.get('SUPABASE_ANON_KEY')))"
```

Detall complet a [README.md](../README.md) §Environment.

---

## 2. Bump de versió (`pubspec.yaml`)

La línia de versió té el format `version: <versionName>+<versionCode>`:

```yaml
version: 1.0.18+21
#        └name─┘ └code┘
```

- **`versionCode` (el `+N`) ha de pujar cada AAB que es pugi a Play.**
  Google Play **rebutja `versionCode` repetits**. (Lliçó real: el `+20` es va
  pujar trencat; per repujar va caldre saltar a `+21` — un code cremat no torna.)
- El `versionName` (1.0.18) només canvia quan vols una etiqueta de versió nova
  visible; pot quedar igual entre builds que només pugen el `code`.
- Edita la línia a [pubspec.yaml](../pubspec.yaml) abans de construir.

---

## 3. Construir l'AAB

Des de l'arrel del repo, amb la branca correcta i el treball ja validat:

```bash
flutter build appbundle --release \
  --dart-define-from-file="$HOME/.config/entertain/local.json"
```

Sortida: `build/app/outputs/bundle/release/app-release.aab`.
Els warnings de KGP (Kotlin Gradle Plugin) i de tree-shaking de fonts són
habituals i inofensius.

Abans de construir: la CI del PR verda (workflow `CI` de GitHub Actions:
`flutter analyze` + `flutter test`, Spec 036) i, en local, la mateixa suite verda.
La porta de merge és **CI verda + validació en dispositiu** (Closed Testing a
Android, TestFlight a iOS). Des del 07/12/2026, la **protecció de branca de
`main`** exigeix el check «analyze + test» verd per fer merge: tot canvi, també
els de documentació, entra per PR (els administradors la poden saltar; no es fa).

**Última versió:** 1.0.35 enviada a revisió a les dues botigues, 07/12/2026
(Android 1.0.35+52 a producció, rollout 100%; iOS build 6, `dc68b96`, a App
Review).

---

## 4. Copiar l'AAB on es puja

Es copia a la carpeta compartida amb Windows, amb el nom `entertain-<name>+<code>.aab`:

```bash
cp build/app/outputs/bundle/release/app-release.aab \
   "/mnt/c/Users/rafa/Claude/entertain/entertain-1.0.18+21.aab"
```

- **Carpeta de pujada:** `/mnt/c/Users/rafa/Claude/entertain/`
- Convenció de nom: `entertain-<versionName>+<versionCode>.aab` (coincidint amb
  `pubspec.yaml`).
- Si una build surt trencada, **esborra-la** d'aquesta carpeta perquè no es pugi
  per error; deixa-hi només la bona.

---

## 5. Publicar a Play Console (Internal testing)

1. **Play Console** → app *Entertain* → **Testing → Internal testing**.
2. **Create new release**.
3. **Upload** l'AAB des de `/mnt/c/Users/rafa/Claude/entertain/`.
4. Omplir les **release notes** (què porta aquesta versió).
5. **Save** → **Review release** → **Save and publish** (Start rollout to
   Internal testing).
6. Els testers (incl. el Pixel 8 Pro de validació) reben l'actualització; primer
   pas de validació abans de promoure a Closed/Production.

Tracks de Play (recordatori): Internal testing → Closed testing → Production.

---

## 6. Checklist ràpid

- [ ] Branca correcta, canvis validats.
- [ ] `~/.config/entertain/local.json` existeix i té les dues claus.
- [ ] `versionCode` pujat respecte a l'últim AAB pujat a Play.
- [ ] Build **amb** `--dart-define-from-file`.
- [ ] AAB copiat a `/mnt/c/Users/rafa/Claude/entertain/` amb el nom de versió.
- [ ] Pujat a Internal testing + release notes + Save and publish.
- [ ] (Després de validar) commit/PR del bump i la feina.

---

## 7. iOS (Codemagic → TestFlight)

iOS no es compila en local (cal macOS). El build el fa **Codemagic** amb el
workflow `ios-testflight` de `codemagic.yaml`, sempre engegat **a mà**.

- **Flutter fixat a 3.44.6** al workflow. Si es canvia la versió local, cal
  canviar-la també allà.
- **Xcode fixat a 26.6** (mai `latest`): a finals de novembre del 2026
  Codemagic va moure `latest` a Xcode 27.2 i el build 4 (1.0.35) va fallar en
  arxivar. Passar a 27.x és una passada pròpia i deliberada. El primer pas del
  workflow comprova la versió, i un test (`ios_build_pinning_test.dart`) impedeix
  tornar a `latest`.
- **Data límit del pin: març 2027.** Avís d'Apple ITMS-90725 (build 5,
  1.0.35): a partir d'abril del 2027 cal compilar amb l'SDK d'iOS 27 (Xcode 27
  o posterior). La migració (Flutter i plugins compatibles, treure el pin a
  26.6, verificar amb un build real) és la tanda «Migració a Xcode 27 / iOS 27
  SDK» del backlog (§9, «Accions en curs»).
- **Pods al mínim de l'app:** el `post_install` del `Podfile` puja a 15.0 tots
  els pods que declaren un deployment target inferior (9.0 / 13.0).
- **Si el build falla:** el pas «Build the signed IPA» imprimeix els errors
  reals de `xcodebuild` (el resum de flutter els amaga) i desa el log verbós,
  amb la clau de Supabase esborrada, com a artefacte
  (`/tmp/xcodebuild_logs/flutter_build_ipa.log`).
- **Número de build d'iOS:** és el comptador de builds del projecte a Codemagic
  (`PROJECT_BUILD_NUMBER`), independent del `versionCode` d'Android. El nom de
  versió surt del `pubspec.yaml`, com a Android.
- **Credencials:** cap al repo. A Codemagic hi ha la integració `entertain_asc`
  (clau de l'API d'App Store Connect) i els grups de variables
  `entertain_ios_signing` (`CERTIFICATE_PRIVATE_KEY`) i `entertain_app`
  (`SUPABASE_URL`, `SUPABASE_ANON_KEY`).
- **Signing:** automàtic; Codemagic crea o recupera el certificat i el perfil
  amb la clau de l'API.
- **Permisos:** el workflow força `PERMISSION_PHOTOS=0` i
  `PERMISSION_NOTIFICATIONS=0` perquè `permission_handler` no compili permisos
  que l'app no demana.
- **Publicació:** el build es puja a App Store Connect (TestFlight). No s'envia
  a revisió externa ni a l'App Store.

