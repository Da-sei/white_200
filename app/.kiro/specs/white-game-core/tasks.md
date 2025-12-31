# タスク分解：白ってな200色あんねん

## タスク概要

このドキュメントは「白ってな200色あんねん」ゲームの実装タスクを、実装可能な単位に分解したものです。各タスクは独立して実装・テスト可能な粒度になっています。

---

## フェーズ1: 基盤構築（P0 - 必須機能）

### タスク1.1: プロジェクト初期設定
**優先度**: P0  
**見積もり**: 30分  
**依存**: なし

**作業内容:**
1. `pubspec.yaml`にvibrationパッケージを追加
2. `flutter pub get`を実行
3. ディレクトリ構造を作成（`lib/screens/`, `lib/models/`, `lib/services/`, `lib/widgets/`, `lib/constants/`）
4. `main.dart`を更新し、縦向き固定を設定
5. MaterialAppの基本設定（テーマカラー等）

**完了条件:**
- [ ] vibrationパッケージがインストールされている
- [ ] ディレクトリ構造が設計書通りに作成されている
- [ ] アプリが縦向き固定で起動する
- [ ] エラーなくビルドできる

---

### タスク1.2: 定数ファイルの作成
**優先度**: P0  
**見積もり**: 30分  
**依存**: タスク1.1

**作業内容:**
1. `lib/constants/colors.dart`を作成
   - AppColorsクラスを実装（primary, secondary, success, error, background）
2. `lib/constants/dimensions.dart`を作成
   - AppDimensionsクラスを実装（spacing, button, typography）
3. `lib/constants/game_config.dart`を作成
   - GameConfigクラスを実装（totalQuestions, feedbackDurationMs等）

**完了条件:**
- [ ] 3つの定数ファイルが作成されている
- [ ] 各定数が設計書通りに定義されている
- [ ] static constで定義されている
- [ ] エラーなくコンパイルできる

---

### タスク1.3: データモデルの実装
**優先度**: P0  
**見積もり**: 1時間  
**依存**: タスク1.1

**作業内容:**
1. `lib/models/game_level.dart`を作成
   - GameLevel enumを実装
   - gridSize, displayName, totalTilesゲッターを実装
2. `lib/models/tile_data.dart`を作成
   - TileDataクラスを実装
   - index, color, isCorrectフィールドを定義
3. `lib/models/game_state.dart`を作成
   - GameStateクラスを実装
   - copyWithメソッドを実装
   - isGameComplete, elapsedTimeゲッターを実装

**完了条件:**
- [ ] 3つのモデルファイルが作成されている
- [ ] 各モデルが設計書通りに実装されている
- [ ] copyWithメソッドが正しく動作する
- [ ] ユニットテストを追加して動作確認

**テストケース:**
```dart
test('GameLevel.totalTiles returns correct value', () {
  expect(GameLevel.level1.totalTiles, 4);
  expect(GameLevel.level2.totalTiles, 25);
  expect(GameLevel.level3.totalTiles, 100);
});

test('GameState.copyWith updates fields correctly', () {
  final state = GameState(selectedLevel: GameLevel.level1);
  final updated = state.copyWith(missCount: 5);
  expect(updated.missCount, 5);
  expect(updated.selectedLevel, GameLevel.level1);
});
```

---

### タスク1.4: ColorGeneratorサービスの実装
**優先度**: P0  
**見積もり**: 1.5時間  
**依存**: タスク1.2, タスク1.3

**作業内容:**
1. `lib/services/color_generator.dart`を作成
2. `generateBaseWhite()`メソッドを実装
   - RGB各値を240-250の範囲でランダム生成
3. `generateDifferentWhite(Color baseColor)`メソッドを実装
   - ベース色から±8-15の範囲で調整
   - clampメソッドで230-255に制限
4. `generateTileSet(int totalTiles)`メソッドを実装
   - タイルセット全体を生成
   - 正解タイルをランダム配置

**完了条件:**
- [ ] ColorGeneratorクラスが実装されている
- [ ] 生成される色が仕様通りの範囲内
- [ ] 正解タイルが必ず1つだけ含まれる
- [ ] ユニットテストで色範囲を検証

**テストケース:**
```dart
test('generateBaseWhite returns color in valid range', () {
  final generator = ColorGenerator();
  for (int i = 0; i < 100; i++) {
    final color = generator.generateBaseWhite();
    expect(color.red, greaterThanOrEqualTo(240));
    expect(color.red, lessThanOrEqualTo(250));
    expect(color.green, greaterThanOrEqualTo(240));
    expect(color.green, lessThanOrEqualTo(250));
    expect(color.blue, greaterThanOrEqualTo(240));
    expect(color.blue, lessThanOrEqualTo(250));
  }
});

test('generateTileSet has exactly one correct tile', () {
  final generator = ColorGenerator();
  final tiles = generator.generateTileSet(25);
  final correctTiles = tiles.where((t) => t.isCorrect).length;
  expect(correctTiles, 1);
  expect(tiles.length, 25);
});
```

---

### タスク1.5: GameManagerサービスの実装
**優先度**: P0  
**見積もり**: 45分  
**依存**: タスク1.3, タスク1.4

**作業内容:**
1. `lib/services/game_manager.dart`を作成
2. `generateNewQuestion(GameLevel level)`メソッドを実装
3. `checkAnswer(List<TileData> tiles, int selectedIndex)`メソッドを実装
4. `shouldProceedToNext(int currentQuestion)`メソッドを実装
5. `isGameComplete(int currentQuestion)`メソッドを実装

**完了条件:**
- [ ] GameManagerクラスが実装されている
- [ ] 正解判定が正しく動作する
- [ ] ゲーム進行の判定が正確
- [ ] ユニットテストで各メソッドを検証

**テストケース:**
```dart
test('checkAnswer returns true for correct tile', () {
  final manager = GameManager();
  final tiles = [
    TileData(index: 0, color: Colors.white, isCorrect: false),
    TileData(index: 1, color: Colors.white70, isCorrect: true),
  ];
  expect(manager.checkAnswer(tiles, 1), true);
  expect(manager.checkAnswer(tiles, 0), false);
});

test('shouldProceedToNext returns correct value', () {
  final manager = GameManager();
  expect(manager.shouldProceedToNext(0), true);
  expect(manager.shouldProceedToNext(3), true);
  expect(manager.shouldProceedToNext(4), false);
});
```

---

### タスク1.6: CustomButtonウィジェットの実装
**優先度**: P0  
**見積もり**: 30分  
**依存**: タスク1.2

**作業内容:**
1. `lib/widgets/custom_button.dart`を作成
2. CustomButtonウィジェットを実装
   - text, onPressed, colorパラメータを定義
   - 最小高さ56pxを確保
   - ボーダーラディウス12px
   - AppColorsを使用

**完了条件:**
- [ ] CustomButtonウィジェットが実装されている
- [ ] ボタンサイズが仕様通り（高さ56px）
- [ ] タップ可能エリアが44px以上
- [ ] ウィジェットテストで表示を確認

---

### タスク1.7: タイトル画面の実装
**優先度**: P0  
**見積もり**: 1.5時間  
**依存**: タスク1.2, タスク1.3, タスク1.6

**作業内容:**
1. `lib/screens/title_screen.dart`を作成
2. StatelessWidgetとして実装
3. UI構成を設計書通りに実装
   - ゲームタイトル表示
   - 3つのレベル選択ボタン（CustomButton使用）
   - ルール説明ボタン（TextButton）
4. ナビゲーション処理を実装
   - レベル選択 → GameScreenへ遷移
   - ルール説明 → RulesScreenへ遷移

**完了条件:**
- [ ] タイトル画面が表示される
- [ ] 3つのレベルボタンが正しく表示される
- [ ] ルール説明ボタンが表示される
- [ ] 各ボタンのタップで遷移する（遷移先は仮画面でOK）
- [ ] SafeAreaで安全エリア対応されている

---

### タスク1.8: ルール説明画面の実装
**優先度**: P0  
**見積もり**: 45分  
**依存**: タスク1.2

**作業内容:**
1. `lib/screens/rules_screen.dart`を作成
2. StatelessWidgetとして実装
3. UI構成を実装
   - AppBarにBackButton
   - ルール説明テキストを表示
   - スクロール可能にする
4. 戻る機能を実装

**完了条件:**
- [ ] ルール説明画面が表示される
- [ ] 説明文が読みやすく表示される
- [ ] BackButtonで前画面に戻れる
- [ ] SafeAreaで安全エリア対応されている

---

### タスク1.9: TileWidgetの実装
**優先度**: P0  
**見積もり**: 1時間  
**依存**: タスク1.2, タスク1.3

**作業内容:**
1. `lib/widgets/tile_widget.dart`を作成
2. StatefulWidgetとして実装
3. タップ時のスケールエフェクトを実装
   - AnimatedScaleを使用
   - タップ時に0.95倍に縮小
4. タイルの描画を実装
   - Container with Border
   - 背景色はTileData.colorを使用

**完了条件:**
- [ ] TileWidgetが実装されている
- [ ] タップ時にスケールダウンする
- [ ] 境界線が表示される
- [ ] onTapコールバックが機能する

---

### タスク1.10: TileGridウィジェットの実装
**優先度**: P0  
**見積もり**: 1時間  
**依存**: タスク1.3, タスク1.9

**作業内容:**
1. `lib/widgets/tile_grid.dart`を作成
2. StatelessWidgetとして実装
3. GridView.builderを使用してグリッドレイアウトを実装
   - SliverGridDelegateWithFixedCrossAxisCount使用
   - crossAxisSpacing, mainAxisSpacing = 2.0
4. AspectRatioで正方形を維持
5. タップイベントの伝播を実装

**完了条件:**
- [ ] TileGridが実装されている
- [ ] グリッドが正方形で表示される
- [ ] タイル間のスペーシングが正しい
- [ ] タップイベントが親に伝わる
- [ ] レスポンシブに対応している

---

### タスク1.11: ゲーム画面の基本実装
**優先度**: P0  
**見積もり**: 2.5時間  
**依存**: タスク1.3, タスク1.4, タスク1.5, タスク1.10

**作業内容:**
1. `lib/screens/game_screen.dart`を作成
2. StatefulWidgetとして実装
3. 状態変数を定義
   - _gameState, _currentTiles, _isTapEnabled
4. initState()を実装
   - GameStateを初期化
   - タイマー開始
   - 最初の問題を生成
5. _generateNewQuestion()メソッドを実装
6. _onTileTap()メソッドを実装（基本版）
   - 正解判定
   - 問題番号の更新
   - ミスカウントの更新
7. UI構成を実装
   - 問題番号表示
   - ミスカウント表示
   - TileGridを配置

**完了条件:**
- [ ] ゲーム画面が表示される
- [ ] タイルグリッドが正しく表示される
- [ ] 問題番号とミスカウントが表示される
- [ ] タイルをタップすると次の問題に進む（正解時）
- [ ] 不正解時にミスカウントが増える
- [ ] 5問クリア後に次の画面に遷移する（仮画面でOK）

---

### タスク1.12: 結果画面の実装
**優先度**: P0  
**見積もり**: 1.5時間  
**依存**: タスク1.2, タスク1.3, タスク1.6

**作業内容:**
1. `lib/screens/result_screen.dart`を作成
2. StatelessWidgetとして実装
3. コンストラクタでclearTime, missCount, levelを受け取る
4. 時間フォーマット関数を実装（小数点第2位まで）
5. UI構成を実装
   - 結果発表タイトル
   - クリアタイム表示
   - ミス回数表示
   - もう一度プレイボタン
   - タイトルに戻るボタン
6. ナビゲーション処理を実装

**完了条件:**
- [ ] 結果画面が表示される
- [ ] クリアタイムが正しくフォーマットされている
- [ ] ミス回数が表示される
- [ ] もう一度プレイで同じレベルのゲーム画面に遷移
- [ ] タイトルに戻るでタイトル画面に戻る

---

## フェーズ2: 機能強化（P1 - 重要機能）

### タスク2.1: FeedbackOverlayウィジェットの実装
**優先度**: P1  
**見積もり**: 1.5時間  
**依存**: タスク1.2

**作業内容:**
1. `lib/widgets/feedback_overlay.dart`を作成
2. StatelessWidgetとして実装
3. isVisible, isCorrectパラメータを定義
4. 円形背景とアイコンを実装
   - 正解: 緑色背景 + ○マーク
   - 不正解: 赤色背景 + ×マーク
5. AnimatedOpacityでフェードイン/アウトを実装
6. Positioned.fillで画面全体をオーバーレイ

**完了条件:**
- [ ] FeedbackOverlayが実装されている
- [ ] 正解/不正解で異なる表示になる
- [ ] フェードイン/アウトアニメーションが動作する
- [ ] 画面中央に表示される

---

### タスク2.2: ゲーム画面にフィードバック表示を統合
**優先度**: P1  
**見積もり**: 1.5時間  
**依存**: タスク1.11, タスク2.1

**作業内容:**
1. GameScreenに_isShowingFeedbackフラグを追加
2. FeedbackOverlayをStackで配置
3. _handleCorrectAnswer()メソッドを実装
   - フィードバック表示
   - 1秒待機
   - 次の問題へ遷移 or 結果画面へ
4. _handleWrongAnswer()メソッドを実装
   - フィードバック表示
   - ミスカウント更新
   - 1秒待機
   - 同じ問題を継続
5. _onTileTap()を更新してフィードバック表示中はタップ無効化

**完了条件:**
- [ ] 正解時に○マークが1秒間表示される
- [ ] 不正解時に×マークが1秒間表示される
- [ ] フィードバック表示中はタップできない
- [ ] アニメーションがスムーズ

---

### タスク2.3: VibrationServiceの実装
**優先度**: P1  
**見積もり**: 1時間  
**依存**: タスク1.1

**作業内容:**
1. `lib/services/vibration_service.dart`を作成
2. vibrationパッケージをimport
3. `vibrateOnWrongAnswer()`メソッドを実装
   - hasVibratorをチェック
   - 100msのバイブレーション
   - エラーハンドリング（try-catch）
4. `cancel()`メソッドを実装

**完了条件:**
- [ ] VibrationServiceが実装されている
- [ ] バイブレーション対応端末で動作する
- [ ] 非対応端末でもエラーが発生しない
- [ ] 実機でテスト完了

---

### タスク2.4: ゲーム画面にバイブレーションを統合
**優先度**: P1  
**見積もり**: 30分  
**依存**: タスク1.11, タスク2.3

**作業内容:**
1. GameScreenにVibrationServiceのインスタンスを追加
2. _handleWrongAnswer()でバイブレーションを呼び出す
3. フィードバック表示と同時に発火
4. disposeでクリーンアップ

**完了条件:**
- [ ] 不正解時にバイブレーションが動作する
- [ ] タイミングが正確（×マーク表示と同時）
- [ ] 実機でテスト完了

---

### タスク2.5: レスポンシブ対応の強化
**優先度**: P1  
**見積もり**: 1.5時間  
**依存**: タスク1.10

**作業内容:**
1. TileGridにMediaQueryを使用した動的サイズ計算を追加
2. 最小タップエリア（44px）を保証
3. 各画面でSafeAreaを確認・調整
4. 小さい画面（iPhone SE）でのテスト
5. 大きい画面（タブレット）でのテスト
6. パディングとマージンの調整

**完了条件:**
- [ ] iPhone SEで正しく表示される
- [ ] iPadで正しく表示される
- [ ] タイルサイズが画面幅に応じて調整される
- [ ] 最小タップエリアが確保されている
- [ ] ノッチ対応ができている

---

## フェーズ3: UI/UX改善（P2 - 推奨機能）

### タスク3.1: 画面遷移アニメーションの実装
**優先度**: P2  
**見積もり**: 1時間  
**依存**: タスク1.7, タスク1.8, タスク1.11, タスク1.12

**作業内容:**
1. PageRouteBuilderを使用したカスタム遷移を実装
2. FadeTransitionを適用
3. 遷移時間を300msに設定
4. 全ての画面遷移に適用

**完了条件:**
- [ ] 全ての画面遷移がフェードになる
- [ ] アニメーションがスムーズ（300ms）
- [ ] パフォーマンスに影響がない

---

### タスク3.2: UI/UXの細かい調整
**優先度**: P2  
**見積もり**: 2時間  
**依存**: 全ての前タスク

**作業内容:**
1. スペーシングの微調整
2. フォントサイズの最適化
3. カラーの微調整（必要に応じて）
4. ボタンのリップルエフェクト確認
5. 全体的なポリッシュ

**完了条件:**
- [ ] 全画面のスペーシングが一貫している
- [ ] フォントサイズが読みやすい
- [ ] タップフィードバックが心地よい
- [ ] 全体的に洗練されている

---

## テスト・検証タスク

### タスク4.1: ユニットテストの作成
**優先度**: P1  
**見積もり**: 2時間  
**依存**: タスク1.3, タスク1.4, タスク1.5

**作業内容:**
1. GameLevelのテスト
2. GameStateのテスト
3. ColorGeneratorのテスト
4. GameManagerのテスト
5. カバレッジ80%以上を目指す

**完了条件:**
- [ ] 各モデル・サービスのテストが作成されている
- [ ] 全テストがパスする
- [ ] カバレッジが80%以上

---

### タスク4.2: ウィジェットテストの作成
**優先度**: P1  
**見積もり**: 2時間  
**依存**: 各ウィジェット実装完了後

**作業内容:**
1. CustomButtonのテスト
2. TileWidgetのテスト
3. FeedbackOverlayのテスト
4. TileGridのテスト

**完了条件:**
- [ ] 各ウィジェットのテストが作成されている
- [ ] タップ動作がテストされている
- [ ] 表示内容がテストされている

---

### タスク4.3: インテグレーションテストの作成
**優先度**: P1  
**見積もり**: 3時間  
**依存**: フェーズ2完了後

**作業内容:**
1. ゲーム全体のフローをテスト
   - タイトル → ゲーム → 結果
2. 正解/不正解のシナリオをテスト
3. 複数レベルでのテスト
4. エッジケースのテスト

**完了条件:**
- [ ] 主要シナリオのテストが作成されている
- [ ] 全テストがパスする
- [ ] エッジケースがカバーされている

---

### タスク4.4: 実機テスト
**優先度**: P1  
**見積もり**: 2時間  
**依存**: フェーズ2完了後

**作業内容:**
1. iOS実機でのテスト（iPhone SE, iPhone 14等）
2. Android実機でのテスト（様々な画面サイズ）
3. バイブレーション動作確認
4. パフォーマンス確認（60fps維持）
5. タップレスポンス確認
6. バグ報告・修正

**完了条件:**
- [ ] iOS実機で正常動作
- [ ] Android実機で正常動作
- [ ] バイブレーションが動作
- [ ] 60fps維持されている
- [ ] タップレスポンスが良好
- [ ] 発見されたバグが全て修正されている

---

## タスク実行順序

### 推奨実行順序（依存関係を考慮）

**Week 1: 基盤構築**
1. タスク1.1: プロジェクト初期設定
2. タスク1.2: 定数ファイルの作成
3. タスク1.3: データモデルの実装
4. タスク1.4: ColorGeneratorサービスの実装
5. タスク1.5: GameManagerサービスの実装

**Week 2: UI実装（前半）**
6. タスク1.6: CustomButtonウィジェットの実装
7. タスク1.7: タイトル画面の実装
8. タスク1.8: ルール説明画面の実装
9. タスク1.9: TileWidgetの実装
10. タスク1.10: TileGridウィジェットの実装

**Week 3: UI実装（後半）+ 機能強化**
11. タスク1.11: ゲーム画面の基本実装
12. タスク1.12: 結果画面の実装
13. タスク2.1: FeedbackOverlayウィジェットの実装
14. タスク2.2: ゲーム画面にフィードバック表示を統合
15. タスク2.3: VibrationServiceの実装
16. タスク2.4: ゲーム画面にバイブレーションを統合

**Week 4: 最終調整 + テスト**
17. タスク2.5: レスポンシブ対応の強化
18. タスク4.1: ユニットテストの作成
19. タスク4.2: ウィジェットテストの作成
20. タスク4.3: インテグレーションテストの作成
21. タスク4.4: 実機テスト
22. タスク3.1: 画面遷移アニメーションの実装
23. タスク3.2: UI/UXの細かい調整

---

## 見積もり合計

- **P0タスク**: 約12時間
- **P1タスク**: 約11.5時間
- **P2タスク**: 約3時間
- **テスト**: 約9時間
- **合計**: 約35.5時間

---

## リスクと対策

### リスク1: バイブレーション実装の困難
**リスク**: プラットフォーム間の差異により実装が複雑化
**対策**: VibrationServiceで抽象化し、エラーハンドリングを徹底

### リスク2: パフォーマンス問題（レベル3）
**リスク**: 100タイルの描画でフレームレート低下
**対策**: 
- constコンストラクタの活用
- RepaintBoundaryの使用
- 早期のパフォーマンステスト実施

### リスク3: 色の微妙な違いの調整
**リスク**: 色差が難しすぎる/簡単すぎる
**対策**: 
- 色生成パラメータを定数化
- テストプレイで調整
- 必要に応じてGameConfigで調整可能にする

### リスク4: 画面サイズ対応の不備
**リスク**: 特定のデバイスで表示崩れ
**対策**: 
- 早い段階で複数デバイスでテスト
- MediaQueryを適切に使用
- SafeAreaを徹底

---

## 成果物チェックリスト

実装完了時に以下を確認:

- [ ] タイトル画面が正しく表示される
- [ ] 3つのレベルが選択可能
- [ ] ルール説明画面が表示できる
- [ ] ゲームが5問連続でプレイできる
- [ ] 正解時に○マークが1秒表示される
- [ ] 不正解時に×マークとバイブが動作する
- [ ] ミス回数が正しくカウントされる
- [ ] クリアタイムが正確に計測される（小数点第2位まで）
- [ ] 結果画面が正しく表示される
- [ ] "もう一度プレイ"が動作する
- [ ] "タイトルに戻る"が動作する
- [ ] 縦向きで最適化されている
- [ ] タイルが画面サイズに応じて調整される
- [ ] 色の違いが微妙で適切な難易度
- [ ] 60fps維持
- [ ] タップレスポンス16ms以内
- [ ] 高速連打時も正常動作
- [ ] バイブレーション非対応端末でも正常動作
- [ ] ユニットテストがパスする
- [ ] ウィジェットテストがパスする
- [ ] インテグレーションテストがパスする
- [ ] iOS実機で動作確認済み
- [ ] Android実機で動作確認済み

---

## 参照ドキュメント

- `requirements.md`: 要件定義書
- `design.md`: 設計書
- `prompt.txt`: 詳細仕様書
