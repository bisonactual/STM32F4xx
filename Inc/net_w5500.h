/*
  net_w5500.h - networking on the W5500's own TCP/IP, for the Flexi-HAL A7 (net_w5500.c)

  Copyright (c) 2026 bisonactual. GNU General Public License, version 3 or later: see net_w5500.c.
*/

#ifndef _NET_W5500_H_
#define _NET_W5500_H_

#include <stdbool.h>

// In the driver's place of enet_init() (at its point of start-up: the network settings keep their place in the
// settings store) and enet_start().
bool net_w5500_init (void);
bool net_w5500_start (void);
// The module's own settings ($795, $796), allocated after every plugin's.
bool net_w5500_settings_init (void);

#endif
