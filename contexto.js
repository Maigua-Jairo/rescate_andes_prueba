
const fs = require('fs');
const path = require('path');

// Nombre del archivo final que contendrá todo el contexto
const OUTPUT_FILE = 'contexto_proyecto_flutter.md';
const ROOT_DIR = __dirname;

// Carpetas que ignoramos porque son pesadas o no contienen código útil
const IGNORE_DIRS = [
    'node_modules',
    '.dart_tool',
    '.flutter-plugins',
    '.flutter-plugins-dependencies',
    '.git',
    '.idea',
    '.vscode',
    'build',
    '.gradle',
    '.expo',
    'coverage',
    'ios/Pods',
    'android/.gradle'
];

// Archivos específicos que no queremos incluir
const IGNORE_FILES = [
    'pubspec.lock',
    'package-lock.json',
    'yarn.lock',
    OUTPUT_FILE,
    'export_context.js'
];

// Extensiones permitidas para proyectos Flutter
const ALLOWED_EXTENSIONS = [
    '.dart',
    '.yaml',
    '.yml',
    '.json',
    '.md',
    '.xml',
    '.gradle',
    '.properties',
    '.plist',
    '.kt',
    '.swift',
    '.sh'
];

function buildContext(currentPath) {
    const items = fs.readdirSync(currentPath);

    for (const item of items) {
        const itemPath = path.join(currentPath, item);
        const stat = fs.statSync(itemPath);

        if (stat.isDirectory()) {
            if (!IGNORE_DIRS.includes(item)) {
                buildContext(itemPath);
            }
        } else {
            const ext = path.extname(item);
            const isAllowedExtension = ALLOWED_EXTENSIONS.includes(ext);

            // Permitimos archivos de configuración ocultos
            const isConfigFile =
                item.startsWith('.') ||
                item.toLowerCase().includes('config');

            if (
                !IGNORE_FILES.includes(item) &&
                (isAllowedExtension || isConfigFile)
            ) {
                try {
                    const content = fs.readFileSync(itemPath, 'utf8');
                    const relativePath = path.relative(ROOT_DIR, itemPath);

                    const separator =
                        '\n\n================================================\n';

                    const fileHeader =
                        `\nARCHIVO: ${relativePath}\n` +
                        '================================================\n\n';

                    fs.appendFileSync(
                        path.join(ROOT_DIR, OUTPUT_FILE),
                        separator + fileHeader + content
                    );

                } catch (error) {
                    console.error(
                        `Error leyendo ${itemPath}:`,
                        error.message
                    );
                }
            }
        }
    }
}

// 1. Inicializar y limpiar el archivo de salida
fs.writeFileSync(
    path.join(ROOT_DIR, OUTPUT_FILE),
    '# Contexto Completo del Proyecto Flutter\n'
);

console.log('Recopilando codigo Flutter y Dart...');

// 2. Ejecutar la lectura
buildContext(ROOT_DIR);

console.log(
    `Listo! Todo el contexto se ha guardado en: ${OUTPUT_FILE}`
);
