import QtQuick

// Rellena su ventana y dibuja su contenido ampliado a Theme.k.
// Dentro, "parent" mide lo mismo que antes, así que el diseño no cambia.
Item {
    default property alias content: inner.data
    anchors.fill: parent

    Item {
        id: inner
        width: parent.width / Theme.k
        height: parent.height / Theme.k
        scale: Theme.k
        transformOrigin: Item.TopLeft
    }
}
