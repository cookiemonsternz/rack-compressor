---
title: "Rack Compressor"
github: "https://github.com/cookiemonsternz/rack-compressor"
description: "A 1u, rack mounted, FET based compressor with a custom circuit designed for a simple user facing interface, with lots of configurability and versatility available on the back."
created_at: "2026-12-14"
total_time: "7h 30m"
---

# December 15, 2026: Circuit design research.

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

# December 16, 2026: More maths!

Welp its now 1am but I decided I wanted to do the next bit tonight, so I went ahead and added in the second part of the circuit, doing the appropriate maths in my [notebook](https://www.desmos.com/notebook/oloyewfdbe/view).
And heres the result!
![Circuit with feedback bit](https://fabricate.hackclub-assets.com/f40c724c63f63a9373742496128eed7f67994bb5771cd5a3ddf16687ec0c532a/image-png/image.png)

Yeah. A bit underwhelming.
Its much less curvy, but its still clearly distorted, and I'm not very happy.
I decided to take a second look at my maths, and found out that I'd been calculating R1 and R2 incorrectly, mixing up my bounds a bit and also just general stupidity. Unfortunately even with the correct calculations, it still looked (and sounded) a bit crap.


This led me to go through and properly verify all the maths (again) and I found that my resistance selections, even with the right formula now, didn't actually satisfy my restraints. Not only was the output gain really low compared to my target, but I was also providing way too little voltage across the source and drain of the JFET.


Optimising this required a bit of guessing and checking, and I ended up having to shift away from 10k for R3. It was made more difficult because I need very precise values to get my desired gain while keeping the right VDS, but eventually I dialed in some numbers with resistors available as basic parts on jlcpcb:
![Circuit with good values](https://fabricate.hackclub-assets.com/b213f77625029d358886a4499eb15feb1ba2f944a8205c6d47057637c0eb2ef6/image-png/image.png)

And yeah, much much better! No visible or audible distortion, and the gain is great (~5% above unity)

All the maths should be up to date at the link, which I'm realising could be a problem as it will also be updated for the previous journal :| In future I will use snapshots reviewers <3
[notebook snapshot](https://www.desmos.com/notebook/oloyewfdbe/view)

**Total time spent: 3h**

# December 16, 2026: VCA into KiCad

Very simple session this one.
Just took the design from falstad and brought it into kicad. Took a minute because the only symbol I could find for the transistor was quite ugly, so I had to make one myself, but wasn't too much of an ordeal.
![KiCad](https://fabricate.hackclub-assets.com/bc222936c08f43e07c80cf9fec175356de07807f6e3e462f71259a012325868b/image-png/image.png)

**Total time spent: 30m**
