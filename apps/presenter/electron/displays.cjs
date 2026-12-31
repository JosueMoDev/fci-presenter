const previewSize = { width: 480, height: 298 };

function describeDisplays(displays, operatorDisplayId) {
  return displays.map((display, index) => ({
    id: String(display.id),
    name: display.label || `Pantalla ${index + 1}`,
    width: Math.round(display.size.width * display.scaleFactor),
    height: Math.round(display.size.height * display.scaleFactor),
    hasOperator: display.id === operatorDisplayId,
    isBuiltIn: display.internal,
  }));
}

function placeOutput(window, display, hasOperator) {
  if (!display) {
    window.hide();
    return;
  }
  if (hasOperator) {
    const { x, y, width, height } = display.workArea;
    window.setAlwaysOnTop(false);
    window.setVisibleOnAllWorkspaces(false);
    window.setBounds({
      x: x + width - previewSize.width,
      y: y + height - previewSize.height,
      ...previewSize,
    });
  } else {
    window.setAlwaysOnTop(true, 'screen-saver');
    window.setVisibleOnAllWorkspaces(true, { visibleOnFullScreen: true, skipTransformProcessType: true });
    window.setBounds(display.bounds);
  }
  window.showInactive();
}

module.exports = { describeDisplays, placeOutput };
