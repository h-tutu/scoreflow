import 'package:flutter_test/flutter_test.dart';
import 'package:scoreflow/app/scoreflow_app.dart';

void main() {
  testWidgets('home shell shows M0 entry points', (tester) async {
    await tester.pumpWidget(const ScoreFlowApp());

    expect(find.text('谱流 ScoreFlow'), findsOneWidget);
    expect(find.text('20 页基准'), findsOneWidget);
    expect(find.text('导入管线'), findsOneWidget);
    expect(find.text('先验证载体，再铺 UI'), findsOneWidget);
  });

  testWidgets('benchmark page opens', (tester) async {
    await tester.pumpWidget(const ScoreFlowApp());
    await tester.tap(find.text('20 页基准'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('虚拟卷基准 · M0'), findsOneWidget);
    expect(find.text('M0 合成版式：只验证布局/绘制/滚动；真实图片解码在 M2 接入。'), findsOneWidget);
  });
}
