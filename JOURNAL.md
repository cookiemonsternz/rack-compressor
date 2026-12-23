---
title: "Rack Compressor"
github: "https://github.com/cookiemonsternz/rack-compressor"
description: "A 1u, rack mounted, FET based compressor with a custom circuit designed for a simple user facing interface, with lots of configurability and versatility available on the back."
created_at: "2026-12-14"
total_time: "20h 30m"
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

# December 16, 2026: Circuit design! Peak detector

The first thing I did today, just quickly, was bring the circuit into LTSpice as well. I just prefer it to falstad for audio as its much quicker to render and generally more useful. Anyway, here it is:
![LTSpice sim](https://fabricate.hackclub-assets.com/eed56770e9eac3277a632678dbc1c29c1cca91d6e85a9271f409dfbcf956ec77/image-png/image.png)

And here are some audio examples (this took me so long to sort oh my god):
Dry:
![Dry audio](https://fabricate.hackclub-assets.com/8157f2ffccdb61c2d802822ddf2833b11eae09ebb5f00aff08fe12cc87f85b41/video-mp4/dry.mp4)
Processed:
![Processed audio](https://fabricate.hackclub-assets.com/ea6dd466d6c027e7a42c1ea7a724bb6f8b55107da558f3e714fc3cb9aa0ed59e/video-mp4/vca_sin_amp.mp4)

Anyway moving on! 
For the peak detector circuit, I'm just using the very basic one straight from wikipedia, with some reasonable default values that I haven't done any math on :)
![Peak detector](https://fabricate.hackclub-assets.com/2ede1cd1d02ae4058800d5e90570eb5c073c3303ae4577a68238807caf15d202/image-png/image.png)

I think it might be a bit too fast, but I'll wait until I've got the circuit fully layed out to decide, so I can here the effect instead of just looking.

My VCA works by having 4.5V be at full volume, and 0V completely cut off. I need to shift the detected peak volume such that below the threshold, the cv is >4.5V, and then as it crosses the threshold, it becomes less than 4.5V.
Effectively: CV = (THRESHOLD + 4.5) - PEAK
Which can be implemented in a circuit as:
![Summing + differential amp](https://fabricate.hackclub-assets.com/75b5000ca15581d58064b8d6bb8729545c1c39892c2fb5eec9fa7df93dc4e83b/image-png/image.png)
Which is the same as:
![Summing + differential amp in one](https://fabricate.hackclub-assets.com/c594eaa80841c692926dfa9588a80e5ce76d1f7d8e0e75dbeee4087d8ba2ff9f/image-png/image.png)

I'm going to be getting the 4.5V from the 15V rail, and just changing the weights on the summing, as by this formula:
![formula](https://fabricate.hackclub-assets.com/7060cefc953e942b9304a4b429779db43d6305c3c452cc4dd4deff88011732ea/image-png/image.png)

...

Unfortunately I can't actually use this one, and have to use two seperate op amps. I did a bunch of math and realised it isn't possible to get 4.5V without changing either the rate of change of the threshold or the peak signal, both of which I am not willing to do.
This is what I settled on:
![Final layout](https://fabricate.hackclub-assets.com/3018817b18bbb00e645f3c3f3a7a130947b0a7a125cd6b315f9c452b4788b910/image-png/image.png)

And heres the full thing in ltspice:
![LTSpice Peak detector](https://fabricate.hackclub-assets.com/6cbe92597e97ce69222c9b8f0d070568035fd8c108100e0d31380db52f3bd5b9/image-png/image.png)
As you can see, when the audio (green), goes above the threshold (cyan), the cv output (red) dips below 4.5V, which will lower the volume of the VCA and compress the signal.

**Total time spent: 2h**

# December 16, 2026: Putting it all together + Math fixes (again!)

Welp I quickly put the whole circuit together, but I was having problems in that not only was my gain reduction not linear, but it was also only going to a maximum of a fivefold reduction, not the twentyfold that my maths said it should be.

Took a bit of figuring out, but eventually I realised I'd read the datasheet wrong. I got my values from the typical parameter graphs, but those I think were for a different transistor in the series. The stated VTO for the j201 is actually ~-1V, not -4.5V :|, and the rds(min) is around 460.

Annnnyyywayyy I did the maths again and picked new resistor values!
[desmos notebook](https://www.desmos.com/notebook/v7qzpd7aa0/view)
![New numbers](https://fabricate.hackclub-assets.com/d92e4afbada8607c301d3c9e573fdf8a9c25d4633b3a905942b448488b888dea/image-png/image.png)

And now I'm getting quite close to the expected gain! its slightly off because the sample audio i'm using is a bit asymmetrical and has some dc offset, but once I put some input decoupling on the circuit it should be great.

The next thing to add is a control for the ratio. This requires multiplying the gate signal by the ratio, such that:
CV = 0.93 - Ratio*(Peak - Threshold)
Which does unfortunately require me to add another op amp, as I need to shift my order of operations such that I calculate Peak-Threshold first.
![Circuit with ratio](https://fabricate.hackclub-assets.com/b6fea2fc2f29f9990705d8db39b1b2dbb68701c924f3dec2d0fa8f57155799be/image-png/image.png)
In the above image, red is the input, blue is the output, pink is the peak volume detected, and green is the gain reduction.

I ended up quickly adding attack and release controls as well, quite an easy thing to add it turns out, just chucking a few potentiometers in the peak detector section.
![Attack / Release circuit](https://fabricate.hackclub-assets.com/9a536ede78bb06a213d9e6dd6efa9133b3ef8755af797b308e50e848dc8efbb7/image-png/image.png)

Heres a wee audio sample from the above:
Dry:
![Drums Dry](https://fabricate.hackclub-assets.com/70ab2d0c2514713de62e4e8f6ecc8fcbe0805408dbd86284325037ed197c3e68/video-mp4/drums-dry.mp4)
Compressed:
![Drums Compressed](https://fabricate.hackclub-assets.com/f5a1c39ba413f511518271bcc97c54b4b7f399ff09e9d6dd4313e92d2574c208/video-mp4/drums_compressed.mp4)

That me done for the day I reckon. My goal for tomorrow is to change from a half wave to full wave rectifier in the peak detector, add a sidechain input, input and output gain controls, and a way to do some metering of input, gain reduction, and output levels. After thats all worked out in ltspice, I'll chuck it into KiCad, sort my pcb, make a case and we should be done!

**Total time spent: 2h 30m**

# December 17, 2026: More circuit design :)

First things first for today, I want to swap from using a half to full wave rectifier. I don't want to deal with the classic diode setup as that will require additional biasing to compensate for voltage drop and overall just cause more problems, so I've found a [handy resource](https://www.ti.com/lit/an/sboa217b/sboa217b.pdf) which gives a design for an op amp based full wave rectifier.

It works well up to ~50kHz at +-10V input, but unfortunately does act as a bit of a high pass filter going down in voltage, rolling off to around 1kHz at +-25mV input. This shouldn't be a massive problem for me though, as I'll have an input gain adjustment which should result in a mostly standardised input level, and compression isn't really needed at tiny voltages as the threshold will almost certainly be above it.

Also, I unfortunately will likely not be able to use the standard TL072 for this one, as it has too low of a gain bandwidth product. Luckily for me, there are a couple other op amps available in jlcpcb's basic parts selection, and the NE5532DR has adequate specs, 10MHz GBW, and a 9V/uS slew rate, which should work perfectly.

And heres the circuit:
![Full wave rectifier](https://fabricate.hackclub-assets.com/f8fc304e34e2314139081ce54cffde9e5c5940d680e907440b9fbb53814920d9/image-png/image.png)
The graph shows the frequency response while for different amplitudes of input, and its got a constant rolloff in terms of actual frequency response for every input amplitude which is good.

And then the time domain output for different input voltages, with a 10kHz sine wave:
![Output for different input voltages](https://fabricate.hackclub-assets.com/9953079ec190b9b336289e90d1c3bc053a79e896b3c10b13531335bd5da50cb1/image-png/image.png)

Looks pretty good :) Making the low voltage one a bit more clear though:
![10k sin, 25mV](https://fabricate.hackclub-assets.com/994beb85250753da1c3af438a12270c9621ba81aba6881dd515bdbd00548414a/image-png/image.png)
Yeah, definitely some distortion, so it'll just be good to make sure that the level is decent.

I chucked it into the main circuit, but ran into a couple issues which took a minute to track down. Turns out the 50R pull down resistor before the thing was completely overwhelming the output op amp of the vca, and causing some horrible clipping, so I just removed it, shouldn't really be necessary in my case, as I don't care about a low input impedance.

After a bunch of tweaking of values in the peak detector circuit (The rectifier kinda threw off my previous numbers), and also adding in actual potentiometer components I found online, this is what I came up with:
![Compressor with rectifier](https://fabricate.hackclub-assets.com/32ac2aab9f71f1375318575e8384b31c5caad94655936a968cd65bbc4664aaea/image-png/image.png)
This is getting quite slow to simulate though - might need to stop combining everything together :(

Heres the audio from the above screenshot:
Dry:
![Drums dry](https://fabricate.hackclub-assets.com/d6b63b468154612f6d5221a5e40fa643600ebfe6a534af33f52e3e035f2164cc/video-mp4/drums-dry.mp4)
Compressed:
![Drums compressed](https://fabricate.hackclub-assets.com/cfb8333f1093289746d75a5f63c352885ccde551d70f86787aebe09e6de741a2/video-mp4/drums_compressed_full_wave_rectifier.mp4)

Oops just after doing that I realised my peak detector isn't quite properly tracking :( Added another buffer in between the output of the peak detector and the threshold subtractor thing and it fixed it :) I feel that perhaps I have a bit of an overreliance on op amps but I am willing to leave this addiction as is for now.

![Output with buffer](https://fabricate.hackclub-assets.com/5bba4fd623ccce0a2ffc8ad541cf2c9d69c7b540fdae0f8f0b06f43134e9c481/image-png/image.png)

Alrighty then, that's the first job off the list done and its already been like 2 hours :/
Next up, sidechain input! Fortunately this ones really easy, and I'm not going to include it in the ltspice sim because theres really no point. Instead of routing the vca output into the rectifier + peak detector, you just take some other signal, so that its volume modulates the amplitude of the main input. Super easy, will just need a basic input section.

Next up is input and output gain :)
My ideal voltage after the input section is +-10V, and line level audio tends to be between +-0.5V to +-2V peak, so I'm going to say I want a maximum gain of 20x, and then a minimum of 0.25x, which should be way more than adequate.

I elected to use a non-inverting amplifier with a fixed gain non inverting amplifier preceded by a voltage dividing potentiometer.
![Input gain stage](https://fabricate.hackclub-assets.com/101c3c45313b35f26d74a8c7123b686ac5c23d4f72a5b4fe329b433161c99fd5/image-png/image.png)
I've used a voltage divider which should allow between 2.5% and 100% of the level through, and then a 20x gain non inverting op amp, for a range of 0.5x-20x gain :)

And then the output gain! This ones a bit more important to get right: when the knob is at 12 o'clock it should be the same level as the input, whereas its mostly expected to have to fiddle with input gain to get the right level. I also need to invert the output, due to the full wave rectifier I added or something, I don't really know, my output is 180 degrees out of phase.

To this end, I've decided to use an inverting op amp with variable gain, which should provide pretty much exactly what I need. In terms of range, I'm not as fussy as with input. Ideally it should be able to scale back down to line level but I'm not too worried if it doesn't, as virtually everything has an input gain adjustment.
I settled on this circuit:
![Output gain](https://fabricate.hackclub-assets.com/54cd5aa3c509db2d9979441b03f56259b62fc872ed2fc00786b0f74ff2787110/image-png/image.png)
This results in the desired output gain, and the trimpot exists so you can align unity gain to the middle of the main gain pot. This has to be there as the main gain pot is an audio taper, so not very easy to fit regular resistor values to. Also each pot is slightly different so its good to have some adjustability.

And this leaves this circuit for the full thing so far:
![Full circuit](https://fabricate.hackclub-assets.com/6a77876d9b4c491c1a53f3b6f96a354f31a3769dae43c1260cead790d4daf58e/image-png/image.png)

This is excluding the sidechain input obviously, which I think will want another input gain stage.

Other than that, the only thing to do is some level monitoring. I want this in a couple of places. I quite enjoy the three light system on the supercharger vst which gives you an easy way to find the right input level for the compressor:
![Supercharger input trim](https://fabricate.hackclub-assets.com/8005180d78eb1e0a7c8b48b0107b3af0d311f02fb3f09abfeb5a4f1e957aaf11/image-png/image.png)

I think something similar to this could be lovely.
Implementation wise, I'll add another peak detector, but with much longer attack and release times, to derive a more general input level, and then just light up the leds depending on the level. Nominal signal level should be between 3V and 8V I think, as this leaves ~3-5V of headroom and makes the threshold control normal ish to use.

Eventually, I settled on this circuit:
![Three led indicator](https://fabricate.hackclub-assets.com/31aa3fb22cec05659ef0628728396ecf88f3949bfe95d5fa0edf55d898af31c1/image-png/image.png)
It uses 4 comparators, 2 of them check whether the level is above or below each threshold, and activate the corresponding led, and the other 2 combine to make a window comparator, checking if the input is inside the bounds and turning on the green led if it is.

Took quite a while to get this sorted, as I'd never used a comparator before so had to do some reading up on them. Turns out they're pretty much just op amps, you can do the same thing with op amps, but they're not really good at handling it as it pushes them rail to rail, so comparators are a better option here (still basic parts as well!). 

I tried doing custom spice models for the diodes, but it kept on freezing ltspice so I just went for a premade model lol.

The peak detector is a similar topology to the other one, expect it isn't adjustable and has quite a long attack and release time, so that the level is very smoothed out.

The full circuit is starting to look quite complicated :|
![Full circuit](https://fabricate.hackclub-assets.com/1838c2449cc91cfd04f55f0f71a3e29993904191c35e64b28b305edce2996d1b/image-png/image.png)

I'm going to split the journal here, I don't like making them too long it stresses me out. Next thing on the agenda for today is the VU meter driver (the thing I just made is just an input level monitor for convenience, I also want a proper VU meter that I can assign to display either input volume, output volume, or gain reduction)

See you soon!

**Total time spent: 4h 30m**

# December 17, 2026: VU Meter

Welp its finally time for the most horrible part.
VU meters, while they're meant to conform to a standard, typically don't, unless you pay an absurd amount of money. After a bit of searching, I managed to find one for pretty cheap on aliexpress which actually provided a datasheet :O

Also found a [lovely article](https://michaelfidler.com/articles/practical-vu-meter-circuits/) which seems to use a very similar model in the example circuit which is great :)

Unfortunately, I'm not going to be able to fully simulation this in LTSpice, as it doesn't really model physical things like a moving coil vu meter. I can build the core of the circuit though so thats something.

Welp I've built the circuit now. I'll go through and explain my choices.
_this below was v1, then i scrapped it and redid it below for v2, the current version. the explanation is about v2 but i wanted to show v1 bc why not_
![VU Meter driver circuit](https://fabricate.hackclub-assets.com/61edd5b74a5d40f68c714875e9e5479dbef6153dce2cb48211661368744e5a7f/image-png/image.png)
_V2_
![VU Meter driver circuit](https://fabricate.hackclub-assets.com/88c19b8ddb1a0f5b4d5a9f0133c3a18bc2dc60bd31fac95ad64516ecf737e76c/image-png/image.png)

Lets start with the input sections. I have one for the two actual audio inputs. All these do is adjust the output scale. They're tuned so that I can adjust a range of approx 3V - 15V to be 0dB on the meter, but I'll probably set it to be around 7V, matching the input monitor three led thing.

The next input section is the one for monitoring the gain adjustment. (Encompassing the blocks labelled CLAMP <1V, OFFSET + SCALE, and CLAMP >0V) Because the actual cv voltage ranges from 0.93V to 0V (full volume to -26dB) I have to offset and scale the level, so I set up a differential amplifier such that the output drives the VU meter between 0uA and 500uA, which goes over its full range, including an offset trimpot for adjusting it properly. I also had to clamp the value at <1V, as the cv goes way higher than this, which would increase the output current past 500uA and posssibly blow up the VU meter, same thing for clamping it at >0V. This isn't as much of a worry with the XXXX

Ok I'm cutting you off there. It's been an extra two hours and i'm having more problems. Will have to pick this up again tomorrow, I'll update with details on the problems then :) Basically just trouble current limiting the audio inputs which is requiring a full change of topology which is tricky as I don't know how full wave rectifiers work. I have legitimately spent two hours just reading circuit design documents and trying stuff - incredibly painful lol.

**Total time spent: 4h**

# December 18, 2026: VU Meter (again)

Ok, I ended up staying up quite late and doing some thinking, and I'm now at the point of trying to figure out the best solution with actual knowledge of what I'm doing.
My original circuit from the other day did work, but I was unhappy with the fact that if I configured 0db as 10V, because my signal can theoretically peak at 15V (and will if someone doesn't set the gain properly), the VU meter could have more than its maximum rated current passed across it and break, so I was trying to add a current limiter to prevent this. Unfortunately, this proved quite tricky, as I didn't have a clue how current limiters worked. My understanding of the rectifier setup I was copying from another design was also shaky at best, so I kept on wandering around blindly in the dark and tripping over at every hurdle. Quite a frustrating experience to say the least. 

Yesterday night, I did a bunch more reading on how the VU Meter works, how rectifiers work, and how current limiters work, and I've decided I'll go through and make my own fully custom design instead of copying the one from before.

Alright, lets start again from scratch.
For the input volume monitoring, I want it to display the average input level, where 0dB is a +-10V peak sine wave. To do this, I need to provide a rectified audio signal as current to the VU meter, where a +-10V peak input provides 500uA peak current. I also want to add current limiting, such that current is hard limited at 500uA as not to damage the meter.

Thus, the signal chain could look like:
1. Input -> Rectifier -> Voltage Limit -> VCCS -> Meter
2. Input -> Rectifier -> Current Limit -> Meter

The original used a topology of Input -> Rectifier -> Meter, without any current limiting. So the natural solution is to add a current limiting circuit in between the rectifier and meter.

In terms of a current limiting circuit, I have a few options. This is the first arrangement I tried:
![Transistor based](https://cdn.hackclub.com/01a286cf-e93e-71e8-927d-3c0625750910/paste-1797558094025.png)
Unfortunately, it is relatively non-linear and also directly depends on the characteristics of the transistor, so will need manual calibration which isn't ideal.

Instead, I'll use a voltage limiter. My three led system goes green for a peak voltage between 3V and 8V, so I'm going to aim for 0dB to be peak voltage 7V. The 500uA is for full scale, e.g +5dB, so 0dB will sit around 350uA.
If the current at 7V peak is 350uA, then +5dB will be at around 10V peak, which is below the theoretical max of 15V. I'll add a voltage clamp at 10V, which should work nicely.

I've decided I'll use the orignal topology from the guide, as it has some quite nice features in it, so doing a bit of experimenting, and it outputs 500uA at 350mV, and 350uA at 250mV. As such, I can say that Meter Current = 1.4 * Input Voltage. So for my 0db at 7V, I'll need to scale the input voltage by 1/28. Easy enough to do with a non-inverting op amp with values of 10k and 270k resistors.

Then the thresholding, which I'll do after scaling to avoid having to be close to the rails on the op amps. I made the threshold adjustable from about 0.25 to 0.4V, so I can adjust it as needed for the specific meters characteristics.

![Input VU meter circuit](https://cdn.hackclub.com/01a28765-88da-79c7-ba17-d44e8c873acf/paste-1797567900827.png)

So yeah! Thats the circuit for the audio input done. I've already completed the gain reduction one, so I'll add that in as well.

![VU meter circuit + gr](https://cdn.hackclub.com/01a28769-9301-7c7a-8649-cb8197963ed2/paste-1797568165489.png)

Next up is output. The output gain should target line level, so it should be +4dB @ 1.75V peak, or 0dB @ 1V peak. Thus, I need to divide the input signal (output volume) by ~2.8. The thresholds and rectifier can be reused which should save on a bunch of components.

And heres the final circuit!
![VU meter circuit + output](https://cdn.hackclub.com/01a28785-412c-70c6-998e-c53183b41cb7/paste-1797569979510.png)

I'm going to say there, that the compressors main circuit is complete!
![Full compressor circuit](https://cdn.hackclub.com/01a2878e-21f9-7010-88f8-dc073a127c62/paste-1797570560408.png)

I'm going to end this journal here, with the next goal to get started on transferring stuff into KiCad and adding all the filtering, switching, and sidechain things that a real circuit needs.

**Total time spent: 4h**

# December 19, 2026: Into KiCad

First job today was laying out the full structure of the circuit in KiCad. I opted to use hierarchical sheets quite extensively, which left me with this structure overall (note the sheets on the left).

![KiCad hierarchical layout](https://cdn.hackclub.com/01a28b7d-b01b-7bba-9d36-921dfd69b115/paste-1797636591508.png)

Next up was slowly going through each sheet and filling them up with the actual components in each section. So, in order:

VCA:
![VCA](https://cdn.hackclub.com/01a28b8c-3416-7631-b329-b2cfe016a974/paste-1797637541387.png)

Rectifier:
![Rectifier](https://cdn.hackclub.com/01a28b94-70db-7571-a690-16ffa9077a43/paste-1797638082328.png)

Peak detector:
![Peak detector](https://cdn.hackclub.com/01a28b9f-4c1a-7664-8bd7-05aac679afd0/paste-1797638793799.png)

Threshold / Ratio:
![Threshold / ratio](https://cdn.hackclub.com/01a28ba8-a6e5-7e78-8d46-19d4e108fc38/paste-1797639406853.png)

I also had to add a proper control for the threshold, as previously I'd been using a magic voltage source. I quickly replaced it with this, which gives a range of 0V to 10V.
![Threshold control](https://cdn.hackclub.com/01a28c8a-de83-7411-adcc-006d6ad13273/paste-1797654231883.png)

Output Gain:
![Output gain](https://cdn.hackclub.com/01a28c90-b569-7971-94f1-be1b6060ae1d/paste-1797654614564.png)

Input Gain:
![Input gain](https://cdn.hackclub.com/01a28c93-ba22-7ea1-84da-9a69a0d90027/paste-1797654812451.png)

LED Peak detector:
![LED peak detector](https://cdn.hackclub.com/01a28c96-97cc-7437-8b71-cccd5380da9c/paste-1797655000200.png)

LED Level indicator:
![LED Level indicator](https://cdn.hackclub.com/01a28ca0-ff06-7c8a-8291-3282bb0dc93e/paste-1797655682357.png)

VU meter input scaling:
![VU meter input scaling](https://cdn.hackclub.com/01a28ca5-0b77-791a-ac1b-85bc2a14250a/paste-1797655947383.png)
Eh you get the gist. 

Now that all thats done, I can get onto properly finishing up the circuit. The things still left to do are:
1. Input / Output connections
2. VU Meter backlight
3. Power supply
4. Test points
5. VU meter switching (selecting between input, output, gr monitoring)
6. probs some other stuff

First up, input and output connections!
I'd ideally want a 2 in 1 xlr & 1/4" TRS connector for inputs, such that you can use either xlr, balanced 1/4", or regular 1/4". 

Balanced inputs do require an additional bit of circuitry, and I found a [lovely article](https://sound-au.com/articles/balanced-2.htm) explaining it (side note, that site is absolutely insane! I wish I found it sooner lol, so much electronics info).

Nevermind I've been doing a bunch of reading and decided that this is a job for tomorrow! Looks like it'll be a bit of work.
Byyyeee!

**Total time spent: 2h**

# December 23, 2026: Final circuit bits

Welp I'm back onto it! Been a few days because I've been quite busy travelling and whatnot, currently up in the north island with family for christmas, but I want to get this done before the new year for those juicy extra scraps :)

Todays goal is to finish off the circuit design, so I guess starting with the balanced line receiver. 
I've decided to go with more of a basic, classic, instrumentation amplifier, which although it has a lower CMRR, which will introduce more noise, it is much more easy to find numbers for and tbh, I'm not trying for a hi-fi compressor. The noise adds character :)
![Balanced line reciever](https://cdn.hackclub.com/01a2a0fd-f51b-7d28-9345-1da2fc9145a4/paste-1797997328733.png)

Then chucking them into KiCad (need another for the sidechain input :)
![Line receiver kicad](https://cdn.hackclub.com/01a2a113-acbd-7c18-b055-9c67bac228f2/paste-1797998751807.png)
![Line receiver circuit kicad](https://cdn.hackclub.com/01a2a113-ff6c-75d0-845e-d1164f094129/paste-1797998773040.png)
_I also added some filtering :)_

Next up is the balanced output, again I've decided to just go with the basic circuit, don't need anything too fancy after all.
![Output kicad](https://cdn.hackclub.com/01a2a13d-8883-7ac8-a547-6271b3dfd97d/paste-1798001494638.png)
![Output circuit kicad](https://cdn.hackclub.com/01a2a13d-dd41-724b-8360-cc3fc0b325db/paste-1798001516354.png)

For the VU meter backlight, I just need a 12V rail made available, so I've opted for one of the basic buck-buck converters. Pretty simple circuit:
![Buck buck circuit](https://cdn.hackclub.com/01a2a1c2-cd53-75a4-96b0-a4309ed2cc9b/paste-1798010227471.png)

Next up, the main power rails (+-15V). For this I'm going for a couple C32078 chips, which can be configured as a step-up and inverting converter. I'm going to power it from 12V, as I already have a 10A 12V dc power supply that I can chuck in the box.
![Step-up / invert circuit](https://cdn.hackclub.com/01a2a1fa-7326-7c3b-93ad-141627ca44de/paste-1798013874059.png)

Alright, thats going to have to be it for tonight. Tmmrw I'll go through and add test points and the vu meter switching, and just generally go over everything and check all the circuits one last time. Byyeee

**Total time spent: 3h**
