# 設計書：白ってな200色あんねん

## 1. アーキテクチャ設計

### 1.1 アーキテクチャパターン
- **パターン**: シンプルなStateful Widget構成
- **状態管理**: Flutterの基本的なStatefulWidget + setState
- **理由**: 
  - 単一画面の状態管理が主体
  - 複雑な状態共有が不要
  - 軽量で理解しやすい

### 1.2 アプリケーション構造
```
lib/
├── main.dart                    # エントリーポイント
├── screens/                     # 画面群
│   ├── title_screen.dart       # タイトル画面
│   ├── rules_screen.dart       # ルール説明画面
│   ├── game_screen.dart        # ゲーム画面
│   └── result_screen.dart      # 結果画面
├── models/                      # データモデル
│   ├── game_level.dart         # レベル定義
│   ├── game_state.dart         # ゲーム状態
│   └── tile_data.dart          # タイル情報
├── services/                    # ビジネスロジック
│   ├── color_generator.dart    # 色生成ロジック
│   ├── game_manager.dart       # ゲーム管理
│   └── vibration_service.dart  # バイブレーション制御
├── widgets/                     # 共通ウィジェット
│   ├── tile_grid.dart          # タイルグリッド
│   ├── feedback_overlay.dart   # フィードバック表示
│   └── custom_button.dart      # カスタムボタン
└── constants/                   # 定数定義
    ├── colors.dart             # カラーパレット
    ├── dimensions.dart         # サイズ定義
    └── game_config.dart        # ゲーム設定値
```

---

## 2. データモデル設計

### 2.1 GameLevel（レベル定義）
```dart
enum GameLevel {
  level1(gridSize: 2, displayName: 'レベル1'),
  level2(gridSize: 5, displayName: 'レベル2'),
  level3(gridSize: 10, displayName: 'レベル3');

  final int gridSize;
  final String displayName;
  
  const GameLevel({
    required this.gridSize,
    required this.displayName,
  });
  
  int get totalTiles => gridSize * gridSize;
}
```

**責務:**
- レベルごとのグリッドサイズ管理
- レベル表示名の提供
- タイル総数の計算

---

### 2.2 GameState（ゲーム状態）
```dart
class GameState {
  final int currentQuestion;      // 現在の問題番号 (0-4)
  final int missCount;            // ミス回数
  final DateTime? startTime;      // ゲーム開始時刻
  final GameLevel selectedLevel;  // 選択中のレベル
  
  GameState({
    this.currentQuestion = 0,
    this.missCount = 0,
    this.startTime,
    required this.selectedLevel,
  });
  
  GameState copyWith({
    int? currentQuestion,
    int? missCount,
    DateTime? startTime,
    GameLevel? selectedLevel,
  });
  
  bool get isGameComplete => currentQuestion >= 5;
  Duration? get elapsedTime => startTime != null 
    ? DateTime.now().difference(startTime!) 
    : null;
}
```

**責務:**
- ゲームの進行状態管理
- 問題番号、ミス回数の追跡
- タイマー計測
- ゲーム完了判定

---

### 2.3 TileData（タイル情報）
```dart
class TileData {
  final int index;          // タイルのインデックス
  final Color color;        // タイルの色
  final bool isCorrect;     // 正解タイルかどうか
  
  const TileData({
    required this.index,
    required this.color,
    required this.isCorrect,
  });
}
```

**責務:**
- 個別タイルの情報保持
- 正解タイルの識別

---

## 3. サービス層設計

### 3.1 ColorGenerator（色生成サービス）
```dart
class ColorGenerator {
  // ベース白色を生成
  Color generateBaseWhite() {
    final random = Random();
    final r = 240 + random.nextInt(11);  // 240-250
    final g = 240 + random.nextInt(11);  // 240-250
    final b = 240 + random.nextInt(11);  // 240-250
    return Color.fromRGBO(r, g, b, 1.0);
  }
  
  // 異なる白色を生成
  Color generateDifferentWhite(Color baseColor) {
    final random = Random();
    final diff = 8 + random.nextInt(8);  // 8-15
    final direction = random.nextBool() ? 1 : -1;
    
    final r = _clamp(baseColor.red + (diff * direction));
    final g = _clamp(baseColor.green + (diff * direction));
    final b = _clamp(baseColor.blue + (diff * direction));
    
    return Color.fromRGBO(r, g, b, 1.0);
  }
  
  int _clamp(int value) => value.clamp(230, 255);
  
  // タイルセットを生成
  List<TileData> generateTileSet(int totalTiles) {
    final baseColor = generateBaseWhite();
    final diffColor = generateDifferentWhite(baseColor);
    final correctIndex = Random().nextInt(totalTiles);
    
    return List.generate(totalTiles, (index) {
      return TileData(
        index: index,
        color: index == correctIndex ? diffColor : baseColor,
        isCorrect: index == correctIndex,
      );
    });
  }
}
```

**責務:**
- 色生成アルゴリズムの実装
- タイルセット全体の生成
- 正解タイルのランダム配置

---

### 3.2 GameManager（ゲーム管理サービス）
```dart
class GameManager {
  final ColorGenerator _colorGenerator = ColorGenerator();
  
  // 新しい問題を生成
  List<TileData> generateNewQuestion(GameLevel level) {
    return _colorGenerator.generateTileSet(level.totalTiles);
  }
  
  // 正解判定
  bool checkAnswer(List<TileData> tiles, int selectedIndex) {
    return tiles[selectedIndex].isCorrect;
  }
  
  // 次の問題へ進むべきか判定
  bool shouldProceedToNext(int currentQuestion) {
    return currentQuestion < 4;  // 0-3の場合は次へ
  }
  
  // ゲーム完了判定
  bool isGameComplete(int currentQuestion) {
    return currentQuestion >= 4;  // 4問目（5問目）完了
  }
}
```

**責務:**
- 問題生成の制御
- 正解判定ロジック
- ゲーム進行の判定

---

### 3.3 VibrationService（バイブレーション制御）
```dart
import 'package:vibration/vibration.dart';

class VibrationService {
  // 不正解時のバイブレーション
  Future<void> vibrateOnWrongAnswer() async {
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        await Vibration.vibrate(duration: 100);
      }
    } catch (e) {
      // バイブレーション非対応端末でもエラーを出さない
      print('Vibration not supported: $e');
    }
  }
  
  // バイブレーションキャンセル
  Future<void> cancel() async {
    try {
      await Vibration.cancel();
    } catch (e) {
      print('Vibration cancel failed: $e');
    }
  }
}
```

**責務:**
- バイブレーション機能の抽象化
- 非対応端末への対応
- エラーハンドリング

---

## 4. 画面設計

### 4.1 TitleScreen（タイトル画面）

**状態:**
- なし（ステートレスでも可）

**UI構成:**
```
SafeArea
└── Column
    ├── Spacer (1)
    ├── Text「白ってな200色あんねん」
    ├── SizedBox (height: 48)
    ├── CustomButton「レベル1 (2×2)」
    ├── SizedBox (height: 16)
    ├── CustomButton「レベル2 (5×5)」
    ├── SizedBox (height: 16)
    ├── CustomButton「レベル3 (10×10)」
    ├── SizedBox (height: 32)
    ├── TextButton「ルール説明」
    └── Spacer (1)
```

**ナビゲーション:**
- レベルボタンタップ → `GameScreen(level: selectedLevel)`へ遷移
- ルール説明ボタンタップ → `RulesScreen()`へ遷移

---

### 4.2 RulesScreen（ルール説明画面）

**状態:**
- なし（ステートレス）

**UI構成:**
```
Scaffold
├── AppBar
│   ├── leading: BackButton
│   └── title: Text「ルール説明」
└── SafeArea
    └── Padding
        └── Column
            ├── Text「遊び方」
            ├── SizedBox (height: 16)
            ├── Text「• 複数の白いタイルから...」
            ├── Text「• 全5問のクリアタイムを競う」
            ├── Text「• 間違えるとミスがカウント」
            ├── Text「• レベルが上がると...」
            └── Spacer
```

**ナビゲーション:**
- BackButton → `pop()`でタイトル画面へ戻る

---

### 4.3 GameScreen（ゲーム画面）

**状態:**
```dart
class _GameScreenState extends State<GameScreen> {
  late GameState _gameState;
  late List<TileData> _currentTiles;
  bool _isShowingFeedback = false;
  bool _isTapEnabled = true;
  
  final GameManager _gameManager = GameManager();
  final VibrationService _vibrationService = VibrationService();
}
```

**UI構成:**
```
Scaffold
├── SafeArea
│   └── Column
│       ├── Padding (header)
│       │   ├── Text「問題 X/5」
│       │   └── Text「ミス: X回」
│       ├── Expanded
│       │   └── TileGrid
│       │       └── GridView.builder
│       │           └── TileWidget (各タイル)
│       └── SizedBox (height: 16)
└── FeedbackOverlay (正解/不正解表示)
```

**ライフサイクル:**
```dart
@override
void initState() {
  super.initState();
  _gameState = GameState(
    selectedLevel: widget.level,
    startTime: DateTime.now(),
  );
  _generateNewQuestion();
}

void _generateNewQuestion() {
  setState(() {
    _currentTiles = _gameManager.generateNewQuestion(
      _gameState.selectedLevel
    );
  });
}

Future<void> _onTileTap(int index) async {
  if (!_isTapEnabled || _isShowingFeedback) return;
  
  setState(() => _isTapEnabled = false);
  
  final isCorrect = _gameManager.checkAnswer(_currentTiles, index);
  
  if (isCorrect) {
    await _handleCorrectAnswer();
  } else {
    await _handleWrongAnswer();
  }
  
  setState(() => _isTapEnabled = true);
}

Future<void> _handleCorrectAnswer() async {
  setState(() => _isShowingFeedback = true);
  
  // ○マークを1秒表示
  await Future.delayed(const Duration(seconds: 1));
  
  setState(() => _isShowingFeedback = false);
  
  // 次の問題へ or 結果画面へ
  if (_gameManager.shouldProceedToNext(_gameState.currentQuestion)) {
    setState(() {
      _gameState = _gameState.copyWith(
        currentQuestion: _gameState.currentQuestion + 1,
      );
    });
    _generateNewQuestion();
  } else {
    _navigateToResult();
  }
}

Future<void> _handleWrongAnswer() async {
  setState(() {
    _isShowingFeedback = true;
    _gameState = _gameState.copyWith(
      missCount: _gameState.missCount + 1,
    );
  });
  
  // バイブレーション
  await _vibrationService.vibrateOnWrongAnswer();
  
  // ×マークを1秒表示
  await Future.delayed(const Duration(seconds: 1));
  
  setState(() => _isShowingFeedback = false);
}

void _navigateToResult() {
  Navigator.of(context).pushReplacement(
    MaterialPageRoute(
      builder: (_) => ResultScreen(
        clearTime: _gameState.elapsedTime!,
        missCount: _gameState.missCount,
        level: _gameState.selectedLevel,
      ),
    ),
  );
}
```

**タップ制御:**
- フィードバック表示中はタップ無効化（`_isTapEnabled = false`）
- 高速連打防止

---

### 4.4 ResultScreen（結果画面）

**状態:**
- 受け取ったデータのみ（ステートレス可）

**UI構成:**
```
Scaffold
└── SafeArea
    └── Column
        ├── Spacer (1)
        ├── Text「結果発表」
        ├── SizedBox (height: 32)
        ├── Text「クリアタイム」
        ├── Text「XX.XX秒」(大きく表示)
        ├── SizedBox (height: 16)
        ├── Text「ミス: X回」
        ├── SizedBox (height: 48)
        ├── CustomButton「もう一度プレイ」
        ├── SizedBox (height: 16)
        ├── CustomButton「タイトルに戻る」
        └── Spacer (1)
```

**時間表示:**
```dart
String _formatTime(Duration duration) {
  final seconds = duration.inMilliseconds / 1000;
  return seconds.toStringAsFixed(2);  // 小数点第2位まで
}
```

**ナビゲーション:**
- もう一度プレイ → `GameScreen(level: widget.level)`へ遷移
- タイトルに戻る → `popUntil`でタイトル画面まで戻る

---

## 5. ウィジェット設計

### 5.1 TileGrid（タイルグリッド）

```dart
class TileGrid extends StatelessWidget {
  final List<TileData> tiles;
  final int gridSize;
  final Function(int) onTileTap;
  final bool enabled;
  
  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.0,  // 正方形
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: gridSize,
            crossAxisSpacing: 2.0,
            mainAxisSpacing: 2.0,
          ),
          itemCount: tiles.length,
          itemBuilder: (context, index) {
            return TileWidget(
              tile: tiles[index],
              onTap: enabled ? () => onTileTap(index) : null,
            );
          },
        ),
      ),
    );
  }
}
```

**責務:**
- グリッドレイアウトの管理
- 画面サイズに応じた自動調整
- タップイベントの伝播

---

### 5.2 TileWidget（個別タイル）

```dart
class TileWidget extends StatefulWidget {
  final TileData tile;
  final VoidCallback? onTap;
}

class _TileWidgetState extends State<TileWidget> {
  bool _isPressed = false;
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          decoration: BoxDecoration(
            color: widget.tile.color,
            border: Border.all(
              color: Colors.grey.shade300,
              width: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}
```

**責務:**
- タイル表示
- タップ時のスケールエフェクト
- 境界線の描画

---

### 5.3 FeedbackOverlay（フィードバック表示）

```dart
class FeedbackOverlay extends StatelessWidget {
  final bool isVisible;
  final bool isCorrect;
  
  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();
    
    return Positioned.fill(
      child: AnimatedOpacity(
        opacity: isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          color: Colors.black26,
          child: Center(
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: isCorrect ? Colors.green : Colors.red,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCorrect ? Icons.check : Icons.close,
                size: 80,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

**責務:**
- 正解/不正解の視覚的フィードバック
- フェードイン/アウトアニメーション
- 画面全体をオーバーレイ

---

### 5.4 CustomButton（カスタムボタン）

```dart
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? color;
  
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,  // 最小44px以上
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
```

**責務:**
- 統一されたボタンデザイン
- 最小タップエリア確保
- カスタマイズ可能な色

---

## 6. 定数定義

### 6.1 AppColors（カラーパレット）

```dart
class AppColors {
  static const primary = Color(0xFF3B82F6);      // Blue
  static const secondary = Color(0xFF6B7280);    // Gray
  static const success = Color(0xFF10B981);      // Green
  static const error = Color(0xFFEF4444);        // Red
  
  static const background = Color(0xFFF3F4F6);
  static const backgroundGradientStart = Color(0xFFF9FAFB);
  static const backgroundGradientEnd = Color(0xFFE5E7EB);
}
```

---

### 6.2 AppDimensions（サイズ定義）

```dart
class AppDimensions {
  // Spacing
  static const double spacingXs = 8.0;
  static const double spacingSm = 12.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;
  
  // Button
  static const double buttonHeight = 56.0;
  static const double buttonRadius = 12.0;
  static const double minTapArea = 44.0;
  
  // Typography
  static const double fontSizeTitle = 36.0;
  static const double fontSizeButton = 18.0;
  static const double fontSizeBody = 16.0;
}
```

---

### 6.3 GameConfig（ゲーム設定値）

```dart
class GameConfig {
  static const int totalQuestions = 5;
  static const int feedbackDurationMs = 1000;
  static const int vibrationDurationMs = 100;
  
  // Color generation
  static const int baseColorMin = 240;
  static const int baseColorMax = 250;
  static const int colorDiffMin = 8;
  static const int colorDiffMax = 15;
  static const int colorClampMin = 230;
  static const int colorClampMax = 255;
}
```

---

## 7. 依存パッケージ

### 7.1 必須パッケージ

```yaml
dependencies:
  flutter:
    sdk: flutter
  vibration: ^2.0.0  # バイブレーション制御
```

### 7.2 パッケージ選定理由

**vibration:**
- iOS/Android両対応
- シンプルなAPI
- バイブレーション非対応端末への対応が容易
- 軽量（追加の権限設定は必要）

---

## 8. 画面遷移設計

### 8.1 遷移フロー

```
TitleScreen
├─→ RulesScreen ──→ (戻る)
└─→ GameScreen ──→ ResultScreen
                    ├─→ GameScreen (もう一度)
                    └─→ TitleScreen (タイトルへ)
```

### 8.2 遷移方法

**push（通常遷移）:**
- TitleScreen → RulesScreen
- TitleScreen → GameScreen

**pushReplacement（置き換え）:**
- GameScreen → ResultScreen（戻るボタンでゲーム画面に戻らないように）

**popUntil（特定画面まで戻る）:**
- ResultScreen → TitleScreen（タイトルに戻るボタン）

---

## 9. パフォーマンス最適化

### 9.1 レンダリング最適化
- `const`コンストラクタの積極利用
- 不要な再ビルドの防止（適切な状態管理）
- `RepaintBoundary`の活用（必要に応じて）

### 9.2 メモリ管理
- タイルデータは問題ごとに生成・破棄
- 大きな画像アセットは使用しない（色のみで構成）
- タイマーやアニメーションの適切な破棄

### 9.3 タップレスポンス
- `GestureDetector`を使用した直接的なタップ検知
- フィードバック中のタップ無効化フラグ
- 非同期処理の適切な制御

---

## 10. エラーハンドリング

### 10.1 バイブレーション
```dart
try {
  await Vibration.vibrate(duration: 100);
} catch (e) {
  // ログ出力のみ、ゲーム進行は継続
  debugPrint('Vibration error: $e');
}
```

### 10.2 画面サイズ
- `MediaQuery`を使用した動的サイズ計算
- `AspectRatio`を使用した比率維持
- `SafeArea`による安全エリア対応

### 10.3 高速連打
- タップ有効/無効フラグによる制御
- フィードバック表示中は全タップ無効

---

## 11. テスト戦略

### 11.1 ユニットテスト
**対象:**
- `ColorGenerator.generateBaseWhite()` - 色範囲の検証
- `ColorGenerator.generateDifferentWhite()` - 色差の検証
- `GameManager.checkAnswer()` - 正解判定の検証
- `GameState.copyWith()` - 状態更新の検証

### 11.2 ウィジェットテスト
**対象:**
- `TitleScreen` - ボタンタップ時の遷移
- `GameScreen` - タイル生成と表示
- `TileWidget` - タップエフェクト
- `FeedbackOverlay` - 表示/非表示の切り替え

### 11.3 インテグレーションテスト
**シナリオ:**
1. タイトル → レベル選択 → ゲーム開始
2. 5問連続正解 → 結果表示
3. 不正解 → ミスカウント増加 → バイブレーション
4. 結果画面 → もう一度プレイ → ゲーム再開
5. 結果画面 → タイトルに戻る → タイトル表示

---

## 12. デバイス対応詳細

### 12.1 画面サイズ対応
```dart
class ResponsiveHelper {
  static double getTileSize(BuildContext context, int gridSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    final availableWidth = screenWidth - 32;  // パディング考慮
    final tileSize = availableWidth / gridSize;
    
    // 最小タップエリア確保
    return max(tileSize, AppDimensions.minTapArea);
  }
}
```

### 12.2 縦向き固定
```dart
// main.dartで設定
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}
```

### 12.3 安全エリア対応
- 全画面で`SafeArea`ウィジェットを使用
- ノッチやステータスバーを考慮した余白自動確保

---

## 13. アニメーション仕様

### 13.1 タップエフェクト
```dart
AnimatedScale(
  scale: _isPressed ? 0.95 : 1.0,
  duration: const Duration(milliseconds: 100),
  curve: Curves.easeInOut,
  child: tileWidget,
)
```

### 13.2 フィードバック表示
```dart
AnimatedOpacity(
  opacity: _isVisible ? 1.0 : 0.0,
  duration: const Duration(milliseconds: 200),
  curve: Curves.easeInOut,
  child: feedbackWidget,
)
```

### 13.3 画面遷移
```dart
PageRouteBuilder(
  pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    return FadeTransition(
      opacity: animation,
      child: child,
    );
  },
  transitionDuration: const Duration(milliseconds: 300),
)
```

---

## 14. セキュリティ・プライバシー

### 14.1 データ管理
- ローカルデータの永続化なし
- ネットワーク通信なし
- 個人情報の収集なし

### 14.2 権限
**Android:**
- `android.permission.VIBRATE` - バイブレーション使用

**iOS:**
- 特別な権限不要（バイブレーションは標準機能）

---

## 15. 実装優先順位

### 15.1 フェーズ1（P0 - 必須機能）
1. **データモデル作成**: GameLevel, GameState, TileData
2. **色生成ロジック**: ColorGenerator実装
3. **タイトル画面**: 基本UI + 遷移
4. **ゲーム画面**: タイル表示 + タップ判定
5. **結果画面**: タイム・ミス表示 + 遷移

### 15.2 フェーズ2（P1 - 重要機能）
1. **フィードバックUI**: FeedbackOverlay実装
2. **バイブレーション**: VibrationService実装
3. **ルール説明画面**: 説明文表示
4. **レスポンシブ対応**: 画面サイズ自動調整

### 15.3 フェーズ3（P2 - 推奨機能）
1. **アニメーション強化**: 画面遷移エフェクト
2. **タップエフェクト**: スケールアニメーション
3. **UI/UX調整**: スペーシング、色調整

---

## 16. 参照ドキュメント

- `requirements.md`: 要件定義書
- `prompt.txt`: 詳細仕様書
- Flutter公式ドキュメント: https://flutter.dev/docs
- vibrationパッケージ: https://pub.dev/packages/vibration
