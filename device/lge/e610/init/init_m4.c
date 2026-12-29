/*
   Copyright (c) 2013, The Linux Foundation. All rights reserved.
   Copyright (c) 2016, The TeamVee-M4 Project. All rights reserved.

   Redistribution and use in source and binary forms, with or without
   modification, are permitted provided that the following conditions are
   met:
    * Redistributions of source code must retain the above copyright
      notice, this list of conditions and the following disclaimer.
    * Redistributions in binary form must reproduce the above
      copyright notice, this list of conditions and the following
      disclaimer in the documentation and/or other materials provided
      with the distribution.
    * Neither the name of The Linux Foundation nor the names of its
      contributors may be used to endorse or promote products derived
      from this software without specific prior written permission.

   THIS SOFTWARE IS PROVIDED "AS IS" AND ANY EXPRESS OR IMPLIED
   WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF
   MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NON-INFRINGEMENT
   ARE DISCLAIMED.  IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS
   BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY,
   OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT
   OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR
   BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY,
   WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE
   OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN
   IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
*/

#include <stdlib.h>
#include <stdio.h>

#include "vendor_init.h"
#include "property_service.h"
#include "log.h"
#include "util.h"

void vendor_load_properties() {
    char o_gversionbb[92];
    char o_dversionbb[92];

    /* TARGET_UNIFIED_DEVICE omits ro.product.* and fingerprint from
     * build.prop, so set them here for the unified E610/E612/E617 image. */
    property_set("gsm.version.baseband", "V20");
    property_set("ro.product.device", "m4");
    property_set("ro.product.model", "m4");
    property_set("ro.build.fingerprint",
        "lge/m4_open_eu/m4:4.1.2/JZO54K/E61020c-EUR-XX.1367460723:user/release-keys");
    property_set("ro.build.description",
        "m4_open_eu-user 4.1.2 JZO54K E61020c-EUR-XX.1367460723 release-keys");

    property_get("gsm.version.baseband", o_gversionbb);
    property_get("ro.product.device", o_dversionbb);

    ERROR("Found %s gsm baseband setting build properties for %s device\n",
          o_gversionbb, o_dversionbb);
}
