//
//  L10n.swift
//  jerry
//
//  Created by Ayariga Bright on 31/12/2026.
//  Copyright © 2026 Naaba Techs LLC. All rights reserved.
//

import Foundation

enum L {
    static let codes = ["fr", "zh", "ja", "hi", "ar", "pt", "de", "ru"]
    static var code: String {
        let s = UserDefaults.standard.string(forKey: "lang") ?? "system"
        return s == "system" ? String(Locale.preferredLanguages.first?.prefix(2) ?? "en") : s
    }
    // fr|zh|ja|hi|ar|pt|de|ru
    static let table: [String: [String]] = [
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
        "Zone": "Zone|区域|領域|क्षेत्र|المنطقة|Zona|Zone|Зона",
        "Trigger": "Déclencheur|触发方式|トリガー|ट्रिगर|المشغّل|Acionador|Auslöser|Триггер",
        "Action": "Action|操作|アクション|क्रिया|الإجراء|Ação|Aktion|Действие",
        "Hold": "Maintenir|按住|押しながら|दबाए रखें|اضغط مع|Segurar|Halten|Удерживать",
        "Reload Devices": "Recharger les appareils|重新加载设备|デバイスを再読み込み|डिवाइस पुनः लोड करें|إعادة تحميل الأجهزة|Recarregar dispositivos|Geräte neu laden|Обновить устройства",
        "Pause Gestures": "Suspendre les gestes|暂停手势|ジェスチャを一時停止|जेस्चर रोकें|إيقاف الإيماءات مؤقتًا|Pausar gestos|Gesten pausieren|Приостановить жесты",
        "Quit Jerry": "Quitter Jerry|退出 Jerry|Jerryを終了|Jerry बंद करें|إنهاء Jerry|Encerrar Jerry|Jerry beenden|Завершить Jerry",
        "Accessibility access is needed": "Accès Accessibilité requis|需要辅助功能权限|アクセシビリティの許可が必要です|एक्सेसिबिलिटी अनुमति चाहिए|يلزم إذن تسهيلات الاستخدام|É preciso acesso de Acessibilidade|Bedienungshilfen-Zugriff nötig|Нужен доступ к универсальному доступу",
        "No touch device found": "Aucun appareil tactile|未找到触控设备|タッチデバイスがありません|कोई टच डिवाइस नहीं मिला|لم يُعثر على جهاز لمس|Nenhum dispositivo de toque|Kein Touch-Gerät gefunden|Сенсорное устройство не найдено",
        "Custom trackpad gestures for your Mac": "Gestes de trackpad personnalisés|为 Mac 自定义触控板手势|Mac用のカスタムジェスチャ|आपके Mac के लिए कस्टम जेस्चर|إيماءات مخصصة لجهاز Mac|Gestos personalizados para o Mac|Eigene Trackpad-Gesten für den Mac|Свои жесты трекпада для Mac"
    ].mapValues { $0.components(separatedBy: "|") }
}

func t(_ key: String) -> String {
    guard let i = L.codes.firstIndex(of: L.code), let row = L.table[key], i < row.count else { return key }
    return row[i]
}
