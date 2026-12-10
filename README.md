# MobiHelp — Instalação e execução

## 1. Instalar o Flutter

**Windows, Linux ou macOS:** instalar o Flutter seguindo as instruções em https://docs.flutter.dev/get-started/install e adicionar o Flutter ao PATH. Instalar também o Git e o Chrome.

**GitHub Codespaces:** abrir o repositório num Codespace e executar no terminal:

```bash
git clone https://github.com/flutter/flutter.git -b stable "$HOME/flutter"
export PATH="$HOME/flutter/bin:$PATH"
echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.bashrc
```

Se o Flutter já estiver instalado, ignorar este passo.

Verificar a instalação:

```bash
flutter doctor
```

## 2. Instalar as dependências

No computador, descarregar ou clonar o repositório e abrir a pasta do projeto no terminal. No Codespaces, utilizar o terminal do projeto.

Na pasta que contém o ficheiro `pubspec.yaml`, executar:

```bash
flutter pub get
```

## 3. Executar a aplicação

### No computador

```bash
flutter run -d chrome
```

### No GitHub Codespaces

```bash
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8080
```

Abrir o separador **Ports**, localizar a porta **8080** e selecionar **Open in Browser**.

Para terminar a execução, pressionar `Ctrl + C` no terminal.

> A aplicação necessita de internet e da configuração existente do Supabase em `lib/config/supabase_config.dart`.
