

Quick update:

I found a critical bug in the preprocessing step which only affects longer documents. Unfortunately, if you've already started the job, it will need to be  **restarted from the beginning** , as I can't use results from the affected documents. The upside is that those documents will be processed faster.

Best,

Riley

---

From: Riley CapshawSent: Tuesday, January 27, 2026 11:02 AMTo: Andreas Bueff <andreas.bueff@liu.se>Subject: Modernbert on Berzelius

Hey!

Sorry for taking so long to get this set up, ran into an unexpected issue. I put everything you need into a github repo, so you should be able to just pull and run that as needed:

[https://github.com/rcapshaw/modernbert-dwie](https://eur01.safelinks.protection.outlook.com/?url=https%3A%2F%2Fgithub.com%2Frcapshaw%2Fmodernbert-dwie&data=05%7C02%7Candreas.bueff%40liu.se%7C7c19738e849043a63f0608de5db89648%7C913f18ec7f264c5fa816784fe9a58edd%7C0%7C0%7C639051244550748994%7CUnknown%7CTWFpbGZsb3d8eyJFbXB0eU1hcGkiOnRydWUsIlYiOiIwLjAuMDAwMCIsIlAiOiJXaW4zMiIsIkFOIjoiTWFpbCIsIldUIjoyfQ%3D%3D%7C0%7C%7C%7C&sdata=KEkNnCE%2Fv5paEbaHa0guZY%2FskYqRAAXBy8ZSsowNM9E%3D&reserved=0 "Original URL: https://github.com/rcapshaw/modernbert-dwie. Click or tap if you trust this link.")

The instructions are in the readme, including the two commands that need to be run and requirements. They can be run in parallel and should not interfere with each other. The outputs are a bunch of pickle files in the output folder (something like res/dwie, though you can change that). Let me know if you need any other information!

Best,

Riley
