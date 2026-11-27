/** @file cursor_macx.mm  Native OS X mouse cursor functions.
 * @ingroup ui
 *
 * @authors Copyright © 2015-2017 Jaakko Keränen <jaakko.keranen@iki.fi>
 *
 * @par License
 * GPL: http://www.gnu.org/licenses/gpl.html
 *
 * <small>This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by the
 * Free Software Foundation; either version 2 of the License, or (at your
 * option) any later version. This program is distributed in the hope that it
 * will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty
 * of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General
 * Public License for more details. You should have received a copy of the GNU
 * General Public License along with this program; if not, see:
 * http://www.gnu.org/licenses</small>
 */

#if !defined (DENG_IOS)

#include <AppKit/AppKit.h>
#include <CoreGraphics/CoreGraphics.h>

void Cursor_TakeMouseDelta(int *dx, int *dy);

void Cursor_SetRelativeMode(bool relative)
{
    CGAssociateMouseAndMouseCursorPosition(relative ? false : true);
    if (relative)
    {
        int dx, dy;
        Cursor_TakeMouseDelta(&dx, &dy); // discard anything accumulated before
    }
}

void Cursor_TakeMouseDelta(int *dx, int *dy)
{
    int32_t x = 0, y = 0;
    CGGetLastMouseDelta(&x, &y);
    *dx = x;
    *dy = y;
}

void Cursor_Show(bool show)
{
    if(show)
    {
        [NSCursor unhide];
    }
    else
    {
        [NSCursor hide];
    }
}

#endif
