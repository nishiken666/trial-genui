import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:genui_firebase_ai/genui_firebase_ai.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '占いアプリ',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const FortuneHomePage(title: 'AI占い師'),
    );
  }
}

class FortuneHomePage extends StatefulWidget {
  const FortuneHomePage({super.key, required this.title});

  final String title;

  @override
  State<FortuneHomePage> createState() => _FortuneHomePageState();
}

class _FortuneHomePageState extends State<FortuneHomePage> {
  late final GenUiManager _genUiManager;
  late final GenUiConversation _genUiConversation;
  final _textController = TextEditingController();
  final _surfaceIds = <String>[];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    // GenUiManagerを作成し、コアウィジェットカタログを提供
    _genUiManager = GenUiManager(catalog: CoreCatalogItems.asCatalog());

    // FirebaseAiContentGeneratorを作成し、占い師の役割を持たせる
    final contentGenerator = FirebaseAiContentGenerator(
      catalog: CoreCatalogItems.asCatalog(),
      systemInstruction: '''
あなたはプロの占い師です。ユーザーから提供された情報（名前、生年月日、質問など）に基づいて、
詳しく神秘的な占い結果を生成してください。

占い結果は以下の要素を含めてください：
- 全体運
- 恋愛運
- 仕事運
- 金運
- ラッキーカラー
- ラッキーナンバー
- 今日のアドバイス

UIを生成する際は、以下のウィジェットを適切に使用してください：
- Heading: タイトルや見出し用
- Text: 本文テキスト用
- Card: 各運勢をカードで表示
- Divider: セクションの区切り用
- Markdown: より装飾的なテキスト表示用

結果は視覚的に魅力的で、読みやすいレイアウトにしてください。
神秘的で前向きな雰囲気を大切にしてください。
      ''',
    );

    // GenUiConversationを作成して全体を統合
    _genUiConversation = GenUiConversation(
      genUiManager: _genUiManager,
      contentGenerator: contentGenerator,
      onSurfaceAdded: _onSurfaceAdded,
      onSurfaceDeleted: _onSurfaceDeleted,
      onTextResponse: _onTextResponse,
      onError: _onError,
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _genUiConversation.dispose();
    super.dispose();
  }

  // 新しいUIサーフェスが追加されたときのコールバック
  void _onSurfaceAdded(SurfaceAdded update) {
    setState(() {
      _surfaceIds.add(update.surfaceId);
      _isLoading = false;
    });
  }

  // UIサーフェスが削除されたときのコールバック
  void _onSurfaceDeleted(SurfaceRemoved update) {
    setState(() {
      _surfaceIds.remove(update.surfaceId);
    });
  }

  // テキストレスポンスが返ってきたときのコールバック
  void _onTextResponse(String text) {
    debugPrint('AI Response: $text');
    setState(() {
      _isLoading = false;
    });
  }

  // エラーが発生したときのコールバック
  void _onError(ContentGeneratorError error) {
    debugPrint('Error: ${error.error}');
    setState(() {
      _isLoading = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('エラーが発生しました: ${error.error}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ユーザーのメッセージを送信
  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    setState(() {
      _isLoading = true;
    });
    _genUiConversation.sendRequest(UserMessage.text(text));
    _textController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Column(
        children: [
          // 説明テキスト
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.purple.shade50,
            child: const Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.purple),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'お名前、生年月日、知りたいことを入力してください',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          // 占い結果表示エリア
          Expanded(
            child: _surfaceIds.isEmpty && !_isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.stars,
                          size: 80,
                          color: Colors.purple.shade200,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'AI占い師があなたの未来を占います',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: _surfaceIds.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_isLoading && index == _surfaceIds.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32.0),
                            child: Column(
                              children: [
                                CircularProgressIndicator(),
                                SizedBox(height: 16),
                                Text('占い中...'),
                              ],
                            ),
                          ),
                        );
                      }
                      final id = _surfaceIds[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: GenUiSurface(
                          host: _genUiConversation.host,
                          surfaceId: id,
                        ),
                      );
                    },
                  ),
          ),
          // 入力エリア
          SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      decoration: const InputDecoration(
                        hintText: '例: 田中太郎、1990年1月1日生まれ、今日の運勢は？',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _sendMessage,
                      enabled: !_isLoading,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () => _sendMessage(_textController.text),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
