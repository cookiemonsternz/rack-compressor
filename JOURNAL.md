---
title: "Rack Compressor"
github: "https://github.com/cookiemonsternz/rack-compressor"
description: "A 1u, rack mounted, FET based compressor with a custom circuit designed for a simple user facing interface, with lots of configurability and versatility available on the back."
created_at: "2026-12-14"
total_time: "4h"
---

# December 15, 2026: Circuit design research.
<!-- fabricate:entry 6361 -->

The type of compressor I'm looking to build is a FET compressor, which work by having a FET as their gain control (obviously). 
I'm going to mock up a naive approach just based on my existing knowledge, and then do some proper research on common techniques.

...

Nevermind that didn't happen. I found a [nice design resource](https://leachlegacy.ece.gatech.edu/ece4435/sp09/dp02a.pdf) which went reasonably in depth into the maths and ended up spending a few hours trying to understand how JFETs work and all the maths behind them.
Here are the fruits of my labor:
[Desmos notebook](https://www.desmos.com/notebook/li5dmz2ph3/view)
![Desmos notebook](https://fabricate.hackclub-assets.com/c85aa6e696f81424fc58eb15cc207835fdf17b3ba4e9f350e7009dfa02c3da0c/image-png/image.png)

Anyway, I ended up finding the right numbers eventually, and simulated a simple vca with the right numbers, which worked perfectly!
![Circuit](https://fabricate.hackclub-assets.com/1a8cfeaf2de028a9f0ee56e303fc6a49e87b7bdce358a1902e7e3478ad22dd5f/image-png/image.png)
Well, there is a bit of distortion in the circuit, but that is expected at the current stage. My job for tomorrow is to implement the feedback thingy which should completely counteract this :)

Till then o/

**Total time spent: 4h**
