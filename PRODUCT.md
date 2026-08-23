# Product

<!-- impeccable:product-schema 1 -->

## Platform

ios

## Stack

Flutter 3.47+ (Dart 3.7+), Provider State Management, SharedPreferences / Local Persistence, Cupertino & Material Design Systems.

## Users

Người chơi mobile tìm kiếm trải nghiệm giải trí nhẹ nhàng, rèn luyện tư duy logic qua các mini-game kinh điển (2048, Cờ Caro Gomoku, Sudoku, v.v.) trong các khoảng thời gian rảnh rỗi hoặc giải trí cùng bạn bè.

## Product Purpose

Cung cấp một sảnh trò chơi (Game Arcade) cao cấp với giao diện tinh tế, hiện đại chuẩn phong cách iOS (Apple Human Interface Guidelines), hiệu ứng chuyển động mượt mà (60/120fps), phản hồi xúc giác chân thực, khả năng chơi offline tiện lợi và mở rộng linh hoạt nhiều tựa game mới.

## Positioning

Khác với các ứng dụng mini game tràn ngập quảng cáo và giao diện chắp vá, Game Arcade mang lại trải nghiệm như một ứng dụng iOS native cao cấp: thiết kế tối giản, bảng màu thanh lịch, animation trau chuốt, bàn cờ tương tác tự nhiên (zoom/pan), tích hợp bot AI thông minh và lưu điểm số tức thì.

## Operating Context

- Trải nghiệm di động 1 tay hoặc 2 tay (chạm vuốt, chụm phóng to/thu nhỏ bàn cờ).
- Chơi đơn (Solo 2048, Solo vs Bot AI Caro) hoặc chơi cùng bạn bè trên cùng thiết bị (Pass & Play 2 Players).
- Khởi động nhanh tức thì, không yêu cầu kết nối mạng bắt buộc khi chơi offline.

## Capabilities and Constraints

- **Sảnh Arcade (Game Hub)**: Lọc danh mục (Puzzle, Strategy, Arcade), thẻ tiêu điểm (Featured Spotlight), xem kỷ lục cá nhân, đề xuất ý tưởng game mới.
- **Game 2048 Classic**: Vuốt 4 hướng, gộp số, cơ chế bảo vệ vuốt nhanh, hiệu ứng slide/merge-pop/spawn, kỷ lục Best Score tự động lưu.
- **Game Cờ Caro (Gomoku 15x15)**: Bàn cờ chuẩn quốc tế với `InteractiveViewer` (zoom/pan mượt mà), chế độ 2 người & Đấu Bot AI (3 cấp độ: Dễ, Chuẩn, Khó), hoàn tác nước đi (Undo), phát hiện thắng thua & làm sáng đường 5 quân chiến thắng.
- **Khả năng mở rộng**: Sẵn sàng tích hợp thêm Sudoku, Snake, Brick Breaker và backend Cloud Database (Supabase / MongoDB / Firebase) cho tính năng đấu Online.

## Brand Commitments

- **Tone & Voice**: Tinh tế, hiện đại, thân thiện, không gây rối mắt.
- **Design Language**: Chuẩn iOS HIG — typography rõ ràng (.SF Pro Display), góc bo cong mềm mại (Continuous Corners), bảng màu tự nhiên (Cream/Sand/Warm Gray), hiệu ứng đổ bóng mờ ảo (Soft Elevation) và viền kính mờ (Frosted Glass/Borders).

## Evidence on Hand

- Toàn bộ codebase Flutter hoàn chỉnh tại `lib/`.
- Màn hình Sảnh chờ: `lib/screens/home_screen.dart`.
- Game 2048: `lib/widgets/game_screen.dart`, `lib/game_provider.dart`.
- Game Caro: `lib/caro/screens/caro_screen.dart`, `lib/caro/caro_provider.dart`, `lib/caro/ai/caro_ai.dart`.
- Bộ kiểm thử tự động `test/widget_test.dart` đạt pass 100%.

## Product Principles

1. **iOS Native Feel First**: Mọi tương tác, cử chỉ vuốt, animation và typography phải mang lại cảm giác nguyên bản và mượt mà nhất trên hệ sinh thái Apple.
2. **Snappy & Responsive**: Thời gian phản hồi tức thì (<16ms), không giật lag khi gộp ô số hay đánh cờ trên bàn 15x15.
3. **Focused Simplicity**: Trải nghiệm chơi game trực diện, không menu phức tạp, không làm phiền người dùng.
4. **Expandable Architecture**: Tách bạch logic game (State Management / Engine) khỏi giao diện (Widgets) để dễ dàng thêm game mới hoặc kết nối Cloud Database.
