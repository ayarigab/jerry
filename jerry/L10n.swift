//
//  L10n.swift
//  jerry
//
//  Created by Ayariga Bright on 31/12/2026.
//  Copyright © 2026 Naaba Techs LLC. All rights reserved.
//

import Foundation

extension L {
    static var resolvedCode: String {
        let stored = UserDefaults.standard.string(forKey: "lang") ?? "system"
        let raw = stored == "system" ? (Locale.preferredLanguages.first ?? "en") : stored
        let lower = raw.lowercased()
        if lower.hasPrefix("zh") { return "zh" }
        let short = String(lower.prefix(2))
        return codes.contains(short) ? short : "en"
    }
}

enum L {
    static let codes = ["fr", "zh", "ja", "hi", "ar", "pt", "de", "ru"]
    static var code: String {
        let s = UserDefaults.standard.string(forKey: "lang") ?? "system"
        return s == "system" ? String(Locale.preferredLanguages.first?.prefix(2) ?? "en") : s
    }
    // fr|zh|ja|hi|ar|pt|de|ru
    static let table: [String: [String]] = [
        "App": "App|应用|アプリ|ऐप|التطبيق|App|App|Приложение",
        "Command failed": "Échec de la commande|命令执行失败|コマンドが失敗しました|कमांड विफल|فشل الأمر|O comando falhou|Befehl fehlgeschlagen|Ошибка команды",
        "Draw a bigger shape": "Dessinez plus grand|请画大一些|もっと大きく描いてください|बड़ा आकार बनाएँ|ارسم شكلاً أكبر|Desenhe uma forma maior|Größer zeichnen|Нарисуйте крупнее",
        "Installing…": "Installation…|正在安装…|インストール中…|इंस्टॉल हो रहा है…|جارٍ التثبيت…|Instalando…|Installieren…|Установка…",
        "Reset": "Réinitialiser|重置|リセット|रीसेट|إعادة ضبط|Redefinir|Zurücksetzen|Сбросить",
        "Restart Now": "Redémarrer|立即重启|今すぐ再起動|अभी पुनः आरंभ करें|إعادة التشغيل الآن|Reiniciar agora|Jetzt neu starten|Перезапустить",
        "Shape saved": "Forme enregistrée|手势已保存|形状を保存しました|आकार सहेजा गया|تم حفظ الشكل|Forma salva|Form gespeichert|Фигура сохранена",
        "Swipes need a Hold key, and 2+ fingers for Anywhere": "Les balayages exigent une touche, et 2 doigts ou plus pour Partout|轻扫需要按住修饰键，任意位置还需两指以上|スワイプには修飾キーが必要で、どこでもの場合は2本指以上|स्वाइप के लिए होल्ड कुंजी चाहिए, और कहीं भी के लिए 2+ उंगलियाँ|السحب يتطلب مفتاحًا، وإصبعين أو أكثر في أي مكان|Deslizes exigem uma tecla, e 2+ dedos em Qualquer lugar|Wischen braucht eine Haltetaste, überall zudem 2+ Finger|Смахиванию нужна клавиша, а в любом месте ещё 2+ пальца",
        "Update available": "Mise à jour disponible|有可用更新|アップデートがあります|अपडेट उपलब्ध है|يتوفر تحديث|Atualização disponível|Update verfügbar|Доступно обновление",
        "Update installed. Restart to finish.": "Mise à jour installée. Redémarrez.|更新已安装，重启后完成。|更新しました。再起動してください。|अपडेट इंस्टॉल हुआ। पुनः आरंभ करें।|تم التثبيت. أعد التشغيل للإكمال.|Atualização instalada. Reinicie.|Update installiert. Bitte neu starten.|Обновление установлено. Перезапустите.",
        "Use the gesture's finger count and Hold keys": "Utilisez les mêmes doigts et touches|请使用该手势的手指数和按键|指定の指の本数とキーを使ってください|जेस्चर की उंगलियाँ और कुंजियाँ उपयोग करें|استخدم عدد الأصابع والمفاتيح المحددة|Use os dedos e teclas do gesto|Fingerzahl und Tasten der Geste verwenden|Используйте те же пальцы и клавиши",
        "configured": "configurés|个已配置|件設定済み|कॉन्फ़िगर किए गए|مُعدّة|configurados|konfiguriert|настроено",
        "Add preset": "Ajouter un préréglage|添加预设|プリセットを追加|प्रीसेट जोड़ें|إضافة إعداد جاهز|Adicionar predefinição|Vorlage hinzufügen|Добавить набор",
        "Browser": "Navigateur|浏览器|ブラウザ|ब्राउज़र|المتصفح|Navegador|Browser|Браузер",
        "Editor": "Éditeur|编辑器|エディタ|एडिटर|المحرر|Editor|Editor|Редактор",
        "Media": "Multimédia|媒体|メディア|मीडिया|الوسائط|Mídia|Medien|Медиа",
        "Drag to reorder": "Glisser pour réordonner|拖动排序|ドラッグで並べ替え|क्रम बदलने के लिए खींचें|اسحب لإعادة الترتيب|Arraste para reordenar|Zum Sortieren ziehen|Перетащите для сортировки",
        "Diagnostics log": "Journal de diagnostic|诊断日志|診断ログ|निदान लॉग|سجل التشخيص|Registro de diagnóstico|Diagnoseprotokoll|Журнал диагностики",
        "Record diagnostics": "Enregistrer le diagnostic|记录诊断信息|診断を記録|निदान रिकॉर्ड करें|تسجيل التشخيص|Registrar diagnóstico|Diagnose aufzeichnen|Записывать диагностику",
        "Copy": "Copier|拷贝|コピー|कॉपी करें|نسخ|Copiar|Kopieren|Копировать",
        "Clear": "Effacer|清除|消去|साफ़ करें|مسح|Limpar|Leeren|Очистить",
        "openJerry": "Ouvrir Jerry|打开 Jerry|Jerryを開く|Jerry खोलें|فتح Jerry|Abrir Jerry|Jerry öffnen|Открыть Jerry",
        "Hide Jerry (keeps running)": "Masquer Jerry (reste actif)|隐藏 Jerry（继续运行）|Jerryを隠す（実行は継続）|Jerry छिपाएँ (चलता रहेगा)|إخفاء Jerry (يستمر بالعمل)|Ocultar Jerry (continua ativo)|Jerry ausblenden (läuft weiter)|Скрыть Jerry (продолжит работу)",
        "Quit Jerry Completely": "Quitter complètement Jerry|完全退出 Jerry|Jerryを完全に終了|Jerry पूरी तरह बंद करें|إنهاء Jerry تمامًا|Encerrar Jerry completamente|Jerry vollständig beenden|Полностью завершить Jerry",
        "Gestures": "Gestes|手势|ジェスチャ|जेस्चर|الإيماءات|Gestos|Gesten|Жесты",
        "Settings": "Réglages|设置|設定|सेटिंग्स|الإعدادات|Ajustes|Einstellungen|Настройки",
        "About": "À propos|关于|情報|परिचय|حول|Sobre|Über|О программе",
        "Add Gesture": "Ajouter un geste|添加手势|ジェスチャを追加|जेस्चर जोड़ें|إضافة إيماءة|Adicionar gesto|Geste hinzufügen|Добавить жест",
        "Reset to Defaults": "Réinitialiser|恢复默认|初期設定に戻す|डिफ़ॉल्ट पर लौटें|استعادة الافتراضي|Restaurar padrões|Zurücksetzen|Сбросить",
        "Import…": "Importer…|导入…|読み込む…|आयात…|استيراد…|Importar…|Importieren…|Импорт…",
        "Export…": "Exporter…|导出…|書き出す…|निर्यात…|تصدير…|Exportar…|Exportieren…|Экспорт…",
        "Theme": "Thème|主题|テーマ|थीम|السمة|Tema|Design|Тема",
        "System": "Système|系统|システム|सिस्टम|النظام|Sistema|System|Системная",
        "Light": "Clair|浅色|ライト|हल्का|فاتح|Claro|Hell|Светлая",
        "Dark": "Sombre|深色|ダーク|गहरा|داكن|Escuro|Dunkel|Тёмная",
        "Accent color": "Couleur d’accent|强调色|アクセントカラー|एक्सेंट रंग|لون التمييز|Cor de destaque|Akzentfarbe|Цвет акцента",
        "Language": "Langue|语言|言語|भाषा|اللغة|Idioma|Sprache|Язык",
        "Sensitivity": "Sensibilité|灵敏度|感度|संवेदनशीलता|الحساسية|Sensibilidade|Empfindlichkeit|Чувствительность",
        "Edge width": "Largeur du bord|边缘宽度|端の幅|किनारे की चौड़ाई|عرض الحافة|Largura da borda|Randbreite|Ширина края",
        "Slide distance": "Distance de glissement|滑动距离|スライド距離|स्लाइड दूरी|مسافة السحب|Distância do deslize|Wischweite|Шаг скольжения",
        "Press threshold": "Seuil de pression|按压阈值|押し込みのしきい値|दबाव सीमा|حد الضغط|Limite de pressão|Druckschwelle|Порог нажатия",
        "Haptic feedback": "Retour haptique|触感反馈|触覚フィードバック|हैप्टिक फ़ीडबैक|الاستجابة اللمسية|Resposta tátil|Haptisches Feedback|Тактильный отклик",
        "Ignore touches while typing": "Ignorer pendant la saisie|打字时忽略触摸|入力中はタッチを無視|टाइप करते समय स्पर्श अनदेखा करें|تجاهل اللمس أثناء الكتابة|Ignorar toques ao digitar|Beim Tippen ignorieren|Игнорировать при наборе",
        "Launch at login": "Ouvrir à la connexion|登录时启动|ログイン時に起動|लॉगिन पर शुरू करें|التشغيل عند تسجيل الدخول|Abrir ao iniciar sessão|Bei Anmeldung starten|Запускать при входе",
        "Record shape": "Enregistrer la forme|录制形状|形を記録|आकृति रिकॉर्ड करें|تسجيل الشكل|Gravar forma|Form aufnehmen|Записать фигуру",
        "Draw now": "Dessinez|请绘制|描いてください|अब बनाएँ|ارسم الآن|Desenhe agora|Jetzt zeichnen|Рисуйте",
        "Reverse direction": "Inverser le sens|反转方向|方向を反転|दिशा उलटें|عكس الاتجاه|Inverter direção|Richtung umkehren|Обратное направление",
        "All apps": "Toutes les apps|所有应用|すべてのアプリ|सभी ऐप|كل التطبيقات|Todos os apps|Alle Apps|Все приложения",
        "Fingers": "Doigts|手指|指|उंगलियाँ|الأصابع|Dedos|Finger|Пальцы",
        "Action": "Action|操作|アクション|क्रिया|الإجراء|Ação|Aktion|Действие",
        "Hold": "Maintenir|按住|押しながら|दबाए रखें|اضغط مع|Segurar|Halten|Удерживать",
        "Reload Devices": "Recharger les appareils|重新加载设备|デバイスを再読み込み|डिवाइस पुनः लोड करें|إعادة تحميل الأجهزة|Recarregar dispositivos|Geräte neu laden|Обновить устройства",
        "Pause Gestures": "Suspendre les gestes|暂停手势|ジェスチャを一時停止|जेस्चर रोकें|إيقاف الإيماءات مؤقتًا|Pausar gestos|Gesten pausieren|Приостановить жесты",
        "Quit Jerry": "Quitter Jerry|退出 Jerry|Jerryを終了|Jerry बंद करें|إنهاء Jerry|Encerrar Jerry|Jerry beenden|Завершить Jerry",
        "Accessibility access is needed": "Accès Accessibilité requis|需要辅助功能权限|アクセシビリティの許可が必要です|एक्सेसिबिलिटी अनुमति चाहिए|يلزم إذن تسهيلات الاستخدام|É preciso acesso de Acessibilidade|Bedienungshilfen-Zugriff nötig|Нужен доступ к универсальному доступу",
        "No touch device found": "Aucun appareil tactile|未找到触控设备|タッチデバイスがありません|कोई टच डिवाइस नहीं मिला|لم يُعثر على جهاز لمس|Nenhum dispositivo de toque|Kein Touch-Gerät gefunden|Сенсорное устройство не найдено",
        "Custom trackpad gestures for your Mac": "Gestes de trackpad personnalisés|为 Mac 自定义触控板手势|Mac用のカスタムジェスチャ|आपके Mac के लिए कस्टम जेस्चर|إيماءات مخصصة لجهاز Mac|Gestos personalizados para o Mac|Eigene Trackpad-Gesten für den Mac|Свои жесты трекпада для Mac",
        "Appearance": "Apparence|外观|外観|दिखावट|المظهر|Aparência|Darstellung|Оформление",
        "Copyright © 2026 Naaba Technologies LLC · GPLv3 License": "Copyright © 2026 Naaba Technologies LLC · Licence GPLv3|版权所有 © 2026 Naaba Technologies LLC · GPLv3 许可证|Copyright © 2026 Naaba Technologies LLC · GPLv3 ライセンス|कॉपीराइट © 2026 Naaba Technologies LLC · GPLv3 लाइसेंस|حقوق النشر © 2026 Naaba Technologies LLC · رخصة GPLv3|Copyright © 2026 Naaba Technologies LLC · Licença GPLv3|Copyright © 2026 Naaba Technologies LLC · GPLv3-Lizenz|Copyright © 2026 Naaba Technologies LLC · Лицензия GPLv3",
        "Unsupported on this macOS version": "Non pris en charge sur cette version de macOS|此 macOS 版本不受支持|この macOS バージョンでは非対応です|इस macOS संस्करण पर समर्थित नहीं|غير مدعوم على إصدار macOS هذا|Não suportado nesta versão do macOS|Auf dieser macOS-Version nicht unterstützt|Не поддерживается в этой версии macOS",
        "Touch input is unavailable. Look for a newer Jerry release.": "L’entrée tactile est indisponible. Recherchez une version plus récente de Jerry.|触摸输入不可用。请查找更新的 Jerry 版本。|タッチ入力は利用できません。新しい Jerry のリリースをご確認ください。|स्पर्श इनपुट उपलब्ध नहीं है। Jerry का नया रिलीज़ देखें।|إدخال اللمس غير متاح. ابحث عن إصدار أحدث من Jerry.|A entrada por toque não está disponível. Procure uma versão mais recente do Jerry.|Touch-Eingabe ist nicht verfügbar. Suchen Sie nach einer neueren Jerry-Version.|Сенсорный ввод недоступен. Найдите более новую версию Jerry.",
        "Releases": "Versions|发布版本|リリース|रिलीज़|الإصدارات|Versões|Releases|Релизы",
        "Updates": "Mises à jour|更新|アップデート|अपडेट|التحديثات|Atualizações|Updates|Обновления",
        "Globally Excluded apps": "Apps exclues globalement|全局排除的应用|グローバル除外アプリ|वैश्विक रूप से बहिष्कृत ऐप|التطبيقات المستبعدة عالميًا|Apps excluídos globalmente|Global ausgeschlossene Apps|Глобально исключённые приложения",
        "Behavior": "Comportement|行为|動作|व्यवहार|السلوك|Comportamento|Verhalten|Поведение",
        "Developer": "Développeur|开发者|開発者|डेवलपर|المطور|Desenvolvedor|Entwickler|Разработчик",
        "Devices": "Appareils|设备|デバイス|डिवाइस|الأجهزة|Dispositivos|Geräte|Устройства",
        "Enabled": "Activé|已启用|有効|सक्षम|مُمكّن|Ativado|Aktiviert|Включено",
        "Zone": "Zone|区域|領域|क्षेत्र|المنطقة|Zona|Zone|Зона",
        "Trigger": "Déclencheur|触发方式|トリガー|ट्रिगर|المشغّل|Acionador|Auslöser|Триггер",
        "Test 2s": "Tester 2 s|测试 2 秒|2秒テスト|2 सेकंड परीक्षण|اختبار 2 ثانية|Testar 2 s|2 s testen|Тест 2 с",
        "Show action HUD": "Show action HUD|显示动作HUD|アクションHUDを表示|एक्शन HUD दिखाएं|إظهار شاشة الإجراء|Mostrar HUD de ação|Actie-HUD tonen|Показать HUD действия",
        "Delete": "Supprimer|删除|削除|हटाएँ|حذف|Excluir|Löschen|Удалить",
        "Press keys…": "Appuyez sur des touches…|请按下按键…|キーを押してください…|कुंजियाँ दबाएँ…|اضغط على مفاتيح…|Pressione teclas…|Tasten drücken…|Нажмите клавиши…",
        "Record": "Enregistrer|录制|記録|रिकॉर्ड करें|تسجيل|Gravar|Aufnehmen|Записать",
        "Recorded": "Enregistré|已录制|記録済み|रिकॉर्ड हो गया|تم التسجيل|Gravado|Aufgenommen|Записано",
        "Choose…": "Choisir…|选择…|選択…|चुनें…|اختر…|Escolher…|Auswählen…|Выбрать…",
        "Command": "Commande|命令|コマンド|कमांड|أمر|Comando|Befehl|Команда",
        "App path or URL": "Chemin d’app ou URL|应用路径或网址|アプリのパスまたはURL|ऐप पथ या URL|مسار التطبيق أو الرابط|Caminho do app ou URL|App-Pfad oder URL|Путь к приложению или URL",
        "Clear excluded": "Effacer les exclusions|清除排除项|除外をクリア|बहिष्करण साफ़ करें|مسح الاستبعادات|Limpar exclusões|Ausschlüsse löschen|Очистить исключения",
        "Exclude app": "Exclure une app|排除应用|アプリを除外|ऐप बहिष्कृत करें|استبعاد تطبيق|Excluir app|App ausschließen|Исключить приложение",
        "Excluded (\\(count))": "Exclues (\\(count))|已排除 (\\(count))|除外 (\\(count))|बहिष्कृत (\\(count))|مستبعدة (\\(count))|Excluídos (\\(count))|Ausgeschlossen (\\(count))|Исключено (\\(count))",
        "Cancel recording": "Annuler l’enregistrement|取消录制|記録をキャンセル|रिकॉर्डिंग रद्द करें|إلغاء التسجيل|Cancelar gravação|Aufnahme abbrechen|Отменить запись",
        "Re-record": "Réenregistrer|重新录制|再記録|फिर से रिकॉर्ड करें|إعادة التسجيل|Gravar novamente|Neu aufnehmen|Перезаписать",
        "Tick a Hold key or use 3+ fingers": "Cochez une touche Maintenir ou utilisez 3 doigts ou plus|请勾选一个按住键或使用 3 指以上|押しながらキーを選択するか3本以上の指を使用してください|कोई होल्ड कुंजी चुनें या 3+ उंगलियाँ उपयोग करें|حدّد مفتاح ضغط مع أو استخدم 3 أصابع أو أكثر|Marque uma tecla Segurar ou use 3+ dedos|Halte-Taste wählen oder 3+ Finger verwenden|Отметьте клавишу удержания или используйте 3+ пальца",
        "Keep Hold keys down while drawing": "Gardez les touches Maintenir enfoncées pendant le tracé|绘制时请按住按住键|描画中は押しながらキーを押したままにしてください|चित्र बनाते समय होल्ड कुंजियाँ दबाए रखें|أبقِ مفاتيح الضغط مع مضغوطة أثناء الرسم|Mantenha as teclas Segurar pressionadas ao desenhar|Halte-Tasten beim Zeichnen gedrückt halten|Удерживайте клавиши удержания во время рисования",
        "Delete this gesture?": "Supprimer ce geste ?|删除此手势？|このジェスチャを削除しますか？|यह जेस्चर हटाएँ?|حذف هذه الإيماءة؟|Excluir este gesto?|Diese Geste löschen?|Удалить этот жест?",
        "Cancel": "Annuler|取消|キャンセル|रद्द करें|إلغاء|Cancelar|Abbrechen|Отмена",
        "Reset all gestures to defaults?": "Rétablir tous les gestes par défaut ?|将所有手势恢复默认？|すべてのジェスチャを初期設定に戻しますか？|सभी जेस्चर डिफ़ॉल्ट पर लौटाएँ?|استعادة جميع الإيماءات إلى الافتراضي؟|Restaurar todos os gestos?|Alle Gesten zurücksetzen?|Сбросить все жесты?",
        "Your current custom gestures and shapes will be replaced.": "Vos gestes et formes personnalisés seront remplacés.|当前的自定义手势和形状将被替换。|現在のカスタムジェスチャと形は置き換えられます。|आपके वर्तमान कस्टम जेस्चर और आकृतियाँ बदल दी जाएँगी।|سيتم استبدال إيماءاتك وأشكالك المخصصة الحالية.|Seus gestos e formas personalizados serão substituídos.|Ihre eigenen Gesten und Formen werden ersetzt.|Ваши текущие жесты и фигуры будут заменены.",
        "Paused": "En pause|已暂停|一時停止中|रुका हुआ|متوقف مؤقتًا|Pausado|Pausiert|На паузе",
        "Active": "Actif|活跃|アクティブ|सक्रिय|نشط|Ativo|Aktiv|Активно",
        "Idle": "Inactif|空闲|待機中|निष्क्रिय|خامل|Inativo|Inaktiv|Ожидание",
        "Grant permission so Jerry can read global gestures and post actions.": "Accordez l’autorisation pour que Jerry puisse lire les gestes globaux et envoyer des actions.|授予权限，以便 Jerry 读取全局手势并发送操作。|Jerry がグローバルジェスチャを読み取り操作を送信できるよう許可してください。|अनुमति दें ताकि Jerry वैश्विक जेस्चर पढ़ सके और क्रियाएँ भेज सके।|امنح الإذن ليتمكن Jerry من قراءة الإيماءات العامة وإرسال الإجراءات.|Conceda permissão para o Jerry ler gestos globais e enviar ações.|Erteilen Sie die Berechtigung, damit Jerry globale Gesten lesen und Aktionen auslösen kann.|Разрешите доступ, чтобы Jerry мог читать глобальные жесты и выполнять действия.",
        "Open Accessibility Settings": "Ouvrir les réglages Accessibilité|打开辅助功能设置|アクセシビリティ設定を開く|एक्सेसिबिलिटी सेटिंग्स खोलें|فتح إعدادات تسهيلات الاستخدام|Abrir Ajustes de Acessibilidade|Bedienungshilfen-Einstellungen öffnen|Открыть настройки универсального доступа",
        "Connect a supported trackpad or reload devices.": "Connectez un trackpad pris en charge ou rechargez les appareils.|请连接受支持的触控板或重新加载设备。|対応トラックパッドを接続するか、デバイスを再読み込みしてください。|समर्थित ट्रैकपैड कनेक्ट करें या डिवाइस पुनः लोड करें।|وصّل لوحة تتبع مدعومة أو أعد تحميل الأجهزة.|Conecte um trackpad compatível ou recarregue os dispositivos.|Schließen Sie ein unterstütztes Trackpad an oder laden Sie Geräte neu.|Подключите поддерживаемый трекпад или обновите устройства.",
        "More": "Plus|更多|その他|अधिक|المزيد|Mais|Mehr|Ещё",
        "Check for Updates": "Rechercher les mises à jour|检查更新|アップデートを確認|अपडेट जाँचें|التحقق من التحديثات|Verificar atualizações|Nach Updates suchen|Проверить обновления",
        "Check once a day": "Vérifier une fois par jour|每天检查一次|1日1回確認|दिन में एक बार जाँचें|التحقق مرة يوميًا|Verificar uma vez por dia|Einmal täglich prüfen|Проверять раз в день",
        "Download": "Télécharger|下载|ダウンロード|डाउनलोड करें|تنزيل|Baixar|Herunterladen|Скачать",
        "Download rejected: signature or notarization failed": "Téléchargement rejeté : la signature ou la notarisation a échoué|下载被拒绝：签名或公证验证失败|ダウンロードが拒否されました：署名または公証の検証に失敗しました|डाउनलोड अस्वीकृत: हस्ताक्षर या नोटरीकरण विफल रहा|تم رفض التنزيل: فشل التوقيع أو التوثيق|Download rejeitado: falha na assinatura ou notarização|Download abgelehnt: Signatur- oder Notarisierungsprüfung fehlgeschlagen|Загрузка отклонена: не пройдена проверка подписи или нотаризации",
        "Downloading…": "Téléchargement…|正在下载…|ダウンロード中…|डाउनलोड हो रहा है…|جارٍ التنزيل…|Baixando…|Wird heruntergeladen…|Загрузка…",
        "Jerry is up to date": "Jerry est à jour|Jerry 已是最新版本|Jerry は最新です|Jerry अद्यतित है|Jerry محدّث بالفعل|O Jerry está atualizado|Jerry ist aktuell|Jerry обновлён",
        "Could not check for update Please try again.": "Impossible de vérifier la mise à jour. Veuillez réessayer.|无法检查更新，请重试。|アップデートを確認できませんでした。もう一度お試しください。|अपडेट जाँच नहीं सका। कृपया पुनः प्रयास करें।|تعذّر التحقق من التحديث. يُرجى المحاولة مرة أخرى.|Não foi possível verificar a atualização. Tente novamente.|Update konnte nicht geprüft werden. Bitte erneut versuchen.|Не удалось проверить обновления. Попробуйте ещё раз.",
        "Quit Jerry, then drag the new copy to Applications": "Quittez Jerry, puis glissez la nouvelle copie dans Applications|退出 Jerry，然后将新副本拖入“应用程序”|Jerry を終了し、新しいコピーをアプリケーションにドラッグしてください|Jerry बंद करें, फिर नई प्रति को Applications में खींचें|أنهِ Jerry، ثم اسحب النسخة الجديدة إلى مجلد التطبيقات|Encerre o Jerry e arraste a nova cópia para Aplicativos|Beenden Sie Jerry und ziehen Sie die neue Kopie in den Programme-Ordner|Завершите Jerry и перетащите новую копию в папку «Программы»",
        "Download failed due to unknown error": "Échec du téléchargement en raison d’une erreur inconnue|下载失败，原因未知|不明なエラーによりダウンロードに失敗しました|अज्ञात त्रुटि के कारण डाउनलोड विफल|فشل التنزيل بسبب خطأ غير معروف|Falha no download devido a erro desconhecido|Download wegen unbekanntem Fehler fehlgeschlagen|Загрузка не удалась из-за неизвестной ошибки",
        "Same gesture as one above. Only the upper one runs.": "Même geste qu’un geste au-dessus. Seul le plus haut s’exécute.|与上方某个手势相同。仅最上面的生效。|上にあるものと同じジェスチャです。一番上のものだけが実行されます。|ऊपर के किसी जेस्चर के समान। केवल सबसे ऊपर वाला चलेगा।|نفس الإيماءة الموجودة أعلاه. يعمل الأعلى فقط.|Mesmo gesto que um acima. Apenas o de cima é executado.|Gleiche Geste wie oben. Nur die obere wird ausgeführt.|Тот же жест, что и выше. Срабатывает только верхний.",
        "Remove": "Retirer|移除|削除|हटाएँ|إزالة|Remover|Entfernen|Удалить",
        "Add app": "Ajouter une app|添加应用|アプリを追加|ऐप जोड़ें|إضافة تطبيق|Adicionar app|App hinzufügen|Добавить приложение",
        "shape not recognised": "forme non reconnue|未识别形状|図形を認識できません|आकृति पहचानी नहीं गई|لم يتم التعرف على الشكل|forma não reconhecida|Form nicht erkannt|фигура не распознана",
        " (BLOCKED: no Accessibility)": " (BLOQUÉ : pas d’accès Accessibilité)|（已阻止：无辅助功能权限）|（ブロック：アクセシビリティ未許可）| (अवरुद्ध: एक्सेसिबिलिटी नहीं)| (محظور: لا يوجد إذن تسهيلات الاستخدام)| (BLOQUEADO: sem Acessibilidade)| (BLOCKIERT: keine Bedienungshilfen)| (ЗАБЛОКИРОВАНО: нет универсального доступа)",
        // Zone
        "left": "Gauche|左侧|左|बाएँ|اليسار|Esquerda|Links|Слева",
        "right": "Droite|右侧|右|दाएँ|اليمين|Direita|Rechts|Справа",
        "top": "Haut|顶部|上|ऊपर|أعلى|Topo|Oben|Сверху",
        "bottom": "Bas|底部|下|नीचे|أسفل|Base|Unten|Снизу",
        "anywhere": "Partout|任意位置|どこでも|कहीं भी|في أي مكان|Em qualquer lugar|Überall|В любом месте",

        // Trigger
        "slide": "Glissement|滑动|スライド|स्लाइड|سحب|Deslizar|Wischen|Скольжение",
        "press": "Pression|按压|押し込み|दबाव|ضغط|Pressionar|Drücken|Нажатие",
        "pressSlide": "Pression + glissement|按压并滑动|押し込み＋スライド|दबाव + स्लाइड|ضغط ثم سحب|Pressionar e deslizar|Drücken + Wischen|Нажатие + скольжение",
        "tap": "Tapotement|轻点|タップ|टैप|نقرة|Toque|Tippen|Касание",
        "shape": "Forme|形状|図形|आकृति|شكل|Forma|Form|Фигура",
        "swipeLeft": "Balayage gauche|向左轻扫|左スワイプ|बाईं ओर स्वाइप|سحب لليسار|Deslizar para a esquerda|Nach links wischen|Свайп влево",
        "swipeRight": "Balayage droite|向右轻扫|右スワイプ|दाईं ओर स्वाइप|سحب لليمين|Deslizar para a direita|Nach rechts wischen|Свайп вправо",
        "swipeUp": "Balayage haut|向上轻扫|上スワイプ|ऊपर स्वाइप|سحب لأعلى|Deslizar para cima|Nach oben wischen|Свайп вверх",
        "swipeDown": "Balayage bas|向下轻扫|下スワイプ|नीचे स्वाइप|سحب لأسفل|Deslizar para baixo|Nach unten wischen|Свайп вниз",

        // Kind — media / keys / system
        "volume": "Volume|音量|音量|वॉल्यूम|مستوى الصوت|Volume|Lautstärke|Громкость",
        "brightness": "Luminosité|亮度|輝度|चमक|السطوع|Brilho|Helligkeit|Яркость",
        "keyboardLight": "Rétroéclairage clavier|键盘背光|キーボードバックライト|कीबोर्ड प्रकाश|إضاءة لوحة المفاتيح|Luz do teclado|Tastaturbeleuchtung|Подсветка клавиатуры",
        "keystroke": "Raccourci clavier|按键|キー入力|कीस्ट्रोक|ضغطة مفتاح|Atalho de teclado|Tastendruck|Нажатие клавиши",
        "open": "Ouvrir|打开|開く|खोलें|فتح|Abrir|Öffnen|Открыть",
        "shell": "Commande shell|Shell 命令|シェルコマンド|शेल कमांड|أمر shell|Comando shell|Shell-Befehl|Команда оболочки",
        "mute": "Mode silencieux|静音|ミュート|म्यूट|كتم الصوت|Silenciar|Stummschalten|Выключить звук",
        "playPause": "Lecture/Pause|播放/暂停|再生/一時停止|चलाएँ/रोकें|تشغيل/إيقاف مؤقت|Reproduzir/Pausar|Wiedergabe/Pause|Воспроизведение/Пауза",
        "nextTrack": "Piste suivante|下一曲|次のトラック|अगला ट्रैक|المقطع التالي|Próxima faixa|Nächster Titel|Следующий трек",
        "previousTrack": "Piste précédente|上一曲|前のトラック|पिछला ट्रैक|المقطع السابق|Faixa anterior|Vorheriger Titel|Предыдущий трек",
        "middleClick": "Clic central|中键单击|中クリック|मध्य क्लिक|نقرة وسطى|Clique do meio|Mittelklick|Средний клик",
        "lockScreen": "Verrouiller l’écran|锁定屏幕|画面をロック|स्क्रीन लॉक करें|قفل الشاشة|Bloquear tela|Bildschirm sperren|Заблокировать экран",
        "screenshot": "Capture d’écran|截屏|スクリーンショット|स्क्रीनशॉट|لقطة شاشة|Captura de tela|Bildschirmfoto|Снимок экрана",
        "missionControl": "Mission Control|调度中心|Mission Control|मिशन कंट्रोल|Mission Control|Mission Control|Mission Control|Mission Control",
        "tabs": "Onglets|标签页|タブ|टैब|علامات التبويب|Abas|Tabs|Вкладки",
        "zoom": "Zoom|缩放|ズーム|ज़ूम|تكبير/تصغير|Zoom|Zoom|Масштаб",
        "undoRedo": "Annuler/Rétablir|撤销/重做|取り消し/やり直し|पूर्ववत/फिर से करें|تراجع/إعادة|Desfazer/Refazer|Rückgängig/Wiederholen|Отменить/Повторить",
        "desktops": "Bureaux|桌面|デスクトップ|डेस्कटॉप|سطح المكتب|Áreas de trabalho|Schreibtische|Рабочие столы",
        "copy": "Copier|复制|コピー|कॉपी करें|نسخ|Copiar|Kopieren|Копировать",
        "paste": "Coller|粘贴|ペースト|पेस्ट करें|لصق|Colar|Einfügen|Вставить",
        "cut": "Couper|剪切|カット|कट करें|قص|Recortar|Ausschneiden|Вырезать",
        "selectAll": "Tout sélectionner|全选|すべて選択|सभी चुनें|تحديد الكل|Selecionar tudo|Alles auswählen|Выделить всё",
        "save": "Enregistrer|保存|保存|सहेजें|حفظ|Salvar|Sichern|Сохранить",
        "find": "Rechercher|查找|検索|खोजें|بحث|Localizar|Suchen|Найти",
        "newTab": "Nouvel onglet|新建标签页|新しいタブ|नया टैब|علامة تبويب جديدة|Nova aba|Neuer Tab|Новая вкладка",
        "closeTab": "Fermer l’onglet|关闭标签页|タブを閉じる|टैब बंद करें|إغلاق علامة التبويب|Fechar aba|Tab schließen|Закрыть вкладку",
        "reopenTab": "Rouvrir l’onglet|重新打开标签页|タブを再度開く|टैब फिर से खोलें|إعادة فتح علامة التبويب|Reabrir aba|Tab wieder öffnen|Открыть вкладку снова",
        "back": "Précédent|后退|戻る|पीछे|رجوع|Voltar|Zurück|Назад",
        "forward": "Suivant|前进|進む|आगे|تقدّم|Avançar|Vorwärts|Вперёд",
        "reload": "Recharger|重新加载|再読み込み|पुनः लोड करें|إعادة تحميل|Recarregar|Neu laden|Обновить",
        "spotlight": "Spotlight|聚焦|Spotlight|स्पॉटलाइट|Spotlight|Spotlight|Spotlight|Spotlight",
        "emoji": "Émojis|表情符号|絵文字|इमोजी|رموز تعبيرية|Emojis|Emojis|Эмодзи",
        "minimize": "Réduire|最小化|最小化|न्यूनतम करें|تصغير|Minimizar|Minimieren|Свернуть",
        "hideApp": "Masquer l’app|隐藏应用|アプリを隠す|ऐप छिपाएँ|إخفاء التطبيق|Ocultar app|App ausblenden|Скрыть приложение",
        "quitApp": "Quitter l’app|退出应用|アプリを終了|ऐप बंद करें|إنهاء التطبيق|Encerrar app|App beenden|Завершить приложение",
        "fullScreen": "Plein écran|全屏|フルスクリーン|पूर्ण स्क्रीन|ملء الشاشة|Tela cheia|Vollbild|Полный экран",
        "forceQuit": "Forcer à quitter|强制退出|強制終了|ज़बरदस्ती बंद करें|إنهاء قسري|Forçar encerramento|Sofort beenden|Принудительно завершить",
        "invertColors": "Inverser les couleurs|反转颜色|色を反転|रंग उलटें|عكس الألوان|Inverter cores|Farben umkehren|Инвертировать цвета",
        "screenZoom": "Zoom d’écran|屏幕缩放|画面ズーム|स्क्रीन ज़ूम|تكبير الشاشة|Zoom da tela|Bildschirmzoom|Масштаб экрана",
        "voiceOver": "VoiceOver|旁白|VoiceOver|VoiceOver|VoiceOver|VoiceOver|VoiceOver|VoiceOver",

        // Kind — window layout (Actions.slots)
        "leftHalf": "Moitié gauche|左半屏|左半分|बायाँ आधा|النصف الأيسر|Metade esquerda|Linke Hälfte|Левая половина",
        "rightHalf": "Moitié droite|右半屏|右半分|दायाँ आधा|النصف الأيمن|Metade direita|Rechte Hälfte|Правая половина",
        "topHalf": "Moitié supérieure|上半屏|上半分|ऊपरी आधा|النصف العلوي|Metade superior|Obere Hälfte|Верхняя половина",
        "bottomHalf": "Moitié inférieure|下半屏|下半分|निचला आधा|النصف السفلي|Metade inferior|Untere Hälfte|Нижняя половина",
        "topLeftQuarter": "Quart supérieur gauche|左上四分之一|左上1/4|ऊपरी-बायाँ चौथाई|الربع العلوي الأيسر|Quadrante superior esquerdo|Viertel oben links|Верхняя левая четверть",
        "topRightQuarter": "Quart supérieur droit|右上四分之一|右上1/4|ऊपरी-दायाँ चौथाई|الربع العلوي الأيمن|Quadrante superior direito|Viertel oben rechts|Верхняя правая четверть",
        "bottomLeftQuarter": "Quart inférieur gauche|左下四分之一|左下1/4|निचला-बायाँ चौथाई|الربع السفلي الأيسر|Quadrante inferior esquerdo|Viertel unten links|Нижняя левая четверть",
        "bottomRightQuarter": "Quart inférieur droit|右下四分之一|右下1/4|निचला-दायाँ चौथाई|الربع السفلي الأيمن|Quadrante inferior direito|Viertel unten rechts|Нижняя правая четверть",
        "leftThird": "Tiers gauche|左三分之一|左1/3|बायाँ तिहाई|الثلث الأيسر|Terço esquerdo|Linkes Drittel|Левая треть",
        "centerThird": "Tiers central|中间三分之一|中央1/3|मध्य तिहाई|الثلث الأوسط|Terço central|Mittleres Drittel|Средняя треть",
        "rightThird": "Tiers droit|右三分之一|右1/3|दायाँ तिहाई|الثلث الأيمن|Terço direito|Rechtes Drittel|Правая треть",
        "leftTwoThirds": "Deux tiers gauches|左三分之二|左2/3|बाएँ दो-तिहाई|الثلثان الأيسران|Dois terços esquerdos|Linke zwei Drittel|Левая две трети",
        "rightTwoThirds": "Deux tiers droits|右三分之二|右2/3|दाएँ दो-तिहाई|الثلثان الأيمنان|Dois terços direitos|Rechte zwei Drittel|Правая две трети",
        "maximizeWindow": "Agrandir la fenêtre|最大化窗口|ウィンドウを最大化|विंडो अधिकतम करें|تكبير النافذة|Maximizar janela|Fenster maximieren|Развернуть окно",
        "centerWindow": "Centrer la fenêtre|窗口居中|ウィンドウを中央に|विंडो मध्य में लाएँ|توسيط النافذة|Centralizar janela|Fenster zentrieren|Центрировать окно",
        "restoreWindow": "Restaurer la fenêtre|恢复窗口|ウィンドウを復元|विंडो पुनर्स्थापित करें|استعادة النافذة|Restaurar janela|Fenster wiederherstellen|Восстановить окно",
        "nextDisplay": "Écran suivant|下一个显示器|次のディスプレイ|अगला डिस्प्ले|الشاشة التالية|Próxima tela|Nächster Bildschirm|Следующий монитор",
        "typeText": "Saisir du texte|输入文本|テキストを入力|पाठ टाइप करें|كتابة نص|Digitar texto|Text eingeben|Ввести текст",
        "pasteText": "Coller du texte|粘贴文本|テキストをペースト|पाठ पेस्ट करें|لصق نص|Colar texto|Text einfügen|Вставить текст",
        "appleShortcut": "Raccourci Apple|Apple 快捷指令|Appleショートカット|Apple शॉर्टकट|اختصار Apple|Atalho Apple|Apple-Kurzbefehl|Команда Apple",
        "spotlightApps": "Spotlight : apps|聚焦：应用|Spotlight：アプリ|स्पॉटलाइट: ऐप|Spotlight: التطبيقات|Spotlight: apps|Spotlight: Apps|Spotlight: приложения",
        "spotlightClipboard": "Spotlight : presse-papiers|聚焦：剪贴板|Spotlight：クリップボード|स्पॉटलाइट: क्लिपबोर्ड|Spotlight: الحافظة|Spotlight: área de transferência|Spotlight: Zwischenablage|Spotlight: буфер обмена",
    ].mapValues { $0.components(separatedBy: "|") }
}

func t(_ key: String) -> String {
    guard let i = L.codes.firstIndex(of: L.code),
          let row = L.table[key],
          i < row.count else {
        return key
    }
    return row[i]
}

func tf(_ key: String, _ args: CVarArg...) -> String {
    let template = t(key)
    return String(format: template, locale: Locale.current, arguments: args)
}

/// Formats camelCase enum keys as readable English labels when no translation is found.
func tEnum(_ rawValue: String) -> String {
    guard let i = L.codes.firstIndex(of: L.code),
          let row = L.table[rawValue],
          i < row.count else {
        return rawValue
            .replacingOccurrences(of: "([A-Z])", with: " $1", options: .regularExpression)
            .capitalized
    }
    return row[i]
}
