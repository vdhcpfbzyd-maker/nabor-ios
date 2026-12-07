import PhotosUI
import SwiftUI
import WidgetKit

struct HomeView: View {
    private let rows: [(String, String)] = [
        ("Часы", "Крупные, строка или тонкие. Время идёт само."),
        ("Дата", "Число, день недели и месяц."),
        ("Месяц", "Сетка. Сегодня подсвечен."),
        ("Погода", "Город пишешь в изменении виджета. Не радар."),
        ("Заряд", "Кольцо или цифры. Ступеньками, не каждую минуту."),
        ("Отсчёт", "Название и дата в изменении виджета."),
        ("Заметка", "Свой текст, тоже в изменении виджета."),
        ("Фото", "Слот в виджете, снимок выбирается ниже."),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Добавь с экрана «Домой». Потом зажми виджет и нажми «Изменить виджет» — там цвет, город, текст и дата.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    VStack(spacing: 10) {
                        ForEach(rows, id: \.0) { row in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(row.0).font(.headline)
                                Text(row.1).font(.subheadline).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }
                    photoBlock
                    Button("Обновить виджеты") {
                        WidgetCenter.shared.reloadAllTimelines()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.white)
                    .foregroundStyle(.black)
                }
                .padding(20)
            }
            .background(Color(red: 0.05, green: 0.05, blue: 0.06).ignoresSafeArea())
            .navigationTitle("Набор")
            .preferredColorScheme(.dark)
        }
    }

    private var photoBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Фото").font(.headline)
            if PhotoStore.canShare {
                Text("Три слота. На виджете выбираешь, какой показать.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text("Группа \(PhotoStore.group) не подписана, поэтому снимок на виджет не доедет. Остальные семь работают без неё. В Sideloadly добавь эту App Group приложению и расширению.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ForEach(1...3, id: \.self) { slot in
                PhotoSlotButton(slot: slot)
            }
        }
    }
}

private struct PhotoSlotButton: View {
    let slot: Int
    @State private var item: PhotosPickerItem?
    @State private var image: UIImage?

    var body: some View {
        PhotosPicker(selection: $item, matching: .images) {
            HStack(spacing: 12) {
                Group {
                    if let image {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        Image(systemName: "photo")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 52, height: 52)
                .background(Color.white.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Фото \(slot)").font(.body.weight(.medium))
                    Text(image == nil ? "Выбрать" : "Заменить")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(10)
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .onAppear { image = PhotoStore.load(slot: slot) }
        .onChange(of: item) { _, newItem in
            guard let newItem else { return }
            Task {
                guard let data = try? await newItem.loadTransferable(type: Data.self),
                      let picked = UIImage(data: data) else { return }
                PhotoStore.save(picked, slot: slot)
                image = PhotoStore.load(slot: slot)
                WidgetCenter.shared.reloadTimelines(ofKind: "photo")
            }
        }
    }
}
