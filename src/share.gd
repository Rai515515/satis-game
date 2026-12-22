# Send the end card to the phone's share menu, or download it.
extends RefCounted

const JS := """
(function(b64, text) {
	const bytes = Uint8Array.from(atob(b64), c => c.charCodeAt(0));
	const file = new File([bytes], 'satisfaction.png', {type: 'image/png'});
	const download = () => {
		const a = document.createElement('a');
		a.href = URL.createObjectURL(file);
		a.download = file.name;
		document.body.appendChild(a);
		a.click();
		a.remove();
	};
	if (navigator.canShare && navigator.canShare({files: [file]})) {
		navigator.share({files: [file], text: text}).catch(e => { if (e.name !== 'AbortError') download(); });
		return 'share';
	}
	download();
	return 'download';
})("%s", %s)
"""

# Returns a short message to show the player.
static func share(image: Image, text: String) -> String:
	if image == null or image.is_empty():
		return "Could not make the picture"
	var png := image.save_png_to_buffer()
	if OS.has_feature("web"):
		var how = JavaScriptBridge.eval(JS % [Marshalls.raw_to_base64(png), JSON.stringify(text)], true)
		return "Picture downloaded" if how == "download" else "Sharing..."
	var f := FileAccess.open("user://satisfaction.png", FileAccess.WRITE)
	if f == null:
		return "Could not save the picture"
	f.store_buffer(png)
	return "Picture saved"
