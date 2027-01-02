import AppKit
import Core

private let groupPaces: [BackgroundPace] = [.halfMinute, .oneMinute, .fiveMinutes, .tenMinutes, .eachSong]

private func groupControls(
  count: Int, pace: BackgroundPace, isBusy: Bool, onPace: @escaping (BackgroundPace) -> Void, onCancel: @escaping () -> Void,
  onUse: @escaping () -> Void
) -> NSView {
  let text = count == 0 ? "Elige dos o más" : count == 1 ? "1 elegida. Falta otra" : "\(count) elegidas"
  let label = AppLabel(text, font: AppFont.body)
  label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
  NSAccessibility.post(element: label, notification: .announcementRequested, userInfo: [.announcement: text])
  let cancel = AppButton("Cancelar", kind: .text, onPress: onCancel)
  let use = AppButton("Usar como fondo", kind: .filled, onPress: onUse)
  use.isEnabled = count >= BackgroundGroup.minImages && !isBusy
  return stretchedColumn(
    [pacePicker(groupPaces, selected: pace, onSelect: onPace), row([label, spacer(), cancel, use], spacing: Spacing.small)],
    spacing: Spacing.medium)
}

extension Screen {
  public func showImageGallery(in window: NSWindow?) {
    let context = self.context
    let work = GalleryWork(context: context)
    var marked: Set<String>?
    var pace = BackgroundPace.oneMinute
    if let group = context.backgroundGroup.state {
      marked = Set(group.images)
      pace = group.pace
    }
    var sheet: GallerySheet?
    var shelf: ImageShelfView?
    let close = { sheet?.close() }
    let use = { (image: StoredImage) in
      work.whileBusy {
        context.backgroundGroup.useOnly(image.name).map { isShown in
          guard isShown else { return "No se pudo abrir \(image.name)." }
          close()
          return nil
        }
      }
    }
    let useGroup = { (names: [String]) in
      work.whileBusy {
        context.backgroundGroup.use(BackgroundGroup(images: names, pace: pace)).map { isShown in
          guard isShown else { return "No se pudo abrir ninguna de las elegidas." }
          close()
          return nil
        }
      }
    }
    let made = ImageShelfView(
      context: context, marked: marked,
      onUse: { image in
        guard let current = marked else { return use(image) }
        marked = current.contains(image.name) ? current.subtracting([image.name]) : current.union([image.name])
        shelf?.marked = marked
      },
      onDelete: { image in work.deleteImage(image) },
      onAdd: { work.addImages() },
      footer: { add, chosen in
        guard marked != nil else {
          let several = AppButton("Elegir varias", kind: .outlined) {
            marked = []
            shelf?.marked = marked
          }
          return row([spacer(), several, add], spacing: Spacing.small)
        }
        return groupControls(
          count: chosen.count, pace: pace, isBusy: work.isBusy,
          onPace: { next in
            pace = next
            shelf?.refresh()
          },
          onCancel: {
            marked = nil
            shelf?.marked = nil
          },
          onUse: { useGroup(chosen) })
      })
    shelf = made
    work.onChange = { [weak made] in
      made?.isAddEnabled = !work.isBusy
      made?.refresh()
    }
    let created = GallerySheet(title: "Imágenes de fondo", status: work.statusView)
    _ = created.body.pin(made)
    work.attach(created)
    sheet = created
    created.present(over: window) {
      sheet = nil
      shelf = nil
      work.onChange = nil
    }
  }
}
