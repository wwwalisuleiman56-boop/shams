// iOS: Xcode > File > New > Target > Widget Extension (اسمه ShamsWidget) ثم استبدل محتواه بهذا الملف
import WidgetKit
import SwiftUI
struct E: TimelineEntry { let date: Date }
struct P: TimelineProvider {
  func placeholder(in c: Context) -> E { E(date: Date()) }
  func getSnapshot(in c: Context, completion: @escaping (E) -> Void) { completion(E(date: Date())) }
  func getTimeline(in c: Context, completion: @escaping (Timeline<E>) -> Void) {
    let now = Date()
    let es = (0..<60).map { E(date: Calendar.current.date(byAdding: .minute, value: $0, to: now)!) }
    completion(Timeline(entries: es, policy: .atEnd))
  }
}
struct V: View {
  let e: E
  var body: some View {
    ZStack { Color(red: 0.06, green: 0.07, blue: 0.15)
      VStack { Text(e.date, style: .time).font(.system(size: 40, weight: .light)).foregroundColor(Color(red: 0.96, green: 0.92, blue: 0.85))
        Text(e.date, style: .date).font(.caption).foregroundColor(Color(red: 1, green: 0.71, blue: 0.23)) } }
  }
}
@main struct ShamsWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "Shams", provider: P()) { V(e: $0) }.configurationDisplayName("شمس").description("الوقت الحالي")
  }
}
