
## Dim stays after a screen was opened twice (`core/client/UI/Overlay.luau`, `presenter.Show`)
Opening a modal screen that is already open calls `Show` again, which counts the veil a second time; one `Close` then
leaves the picture grey and out of focus. Change: `if info.modal and not made.dims then dim(true) end`, asked before
`made.dims = info.modal`. Stand-in: decor closes its chest before it opens it again.
