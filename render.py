"""Render the original wallpaper with librsvg in the target root."""
import ctypes as c
svg = c.CDLL("librsvg-2.so.2")
cairo = c.CDLL("libcairo.so.2")
def call(lib, name, result, *args):
    method = getattr(lib, name)
    method.restype, method.argtypes = result, args
    return method
ptr=c.c_void_p
path=b"/usr/share/frost-desktop/Aurora."
image=call(svg,"rsvg_handle_new_from_file",ptr,c.c_char_p,ptr)(path+b"svg",None)
assert image
surface=call(cairo,"cairo_image_surface_create",ptr,c.c_int,c.c_int,c.c_int)(0,2560,1600)
ctx=call(cairo,"cairo_create",ptr,ptr)(surface)
assert call(svg,"rsvg_handle_render_cairo",c.c_int,ptr,ptr)(image,ctx)
assert call(cairo,"cairo_surface_write_to_png",c.c_int,ptr,c.c_char_p)(surface,path+b"png")==0
