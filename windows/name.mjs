// Puts the game's name and icon on love.exe. Usage: node name.mjs love.exe icon.ico out.exe
import * as fs from "node:fs";
import * as R from "resedit";
const [, , from, icon, to] = process.argv;
const exe = R.NtExecutable.from(fs.readFileSync(from), { ignoreCert: true });
const res = R.NtExecutableResource.from(exe);
const images = R.Data.IconFile.from(fs.readFileSync(icon)).icons.map((i) => i.data);
for (const g of R.Resource.IconGroupEntry.fromEntries(res.entries))
  R.Resource.IconGroupEntry.replaceIconsForResource(res.entries, g.id, g.lang, images);
const info = R.Resource.VersionInfo.fromEntries(res.entries)[0];
info.setFileVersion(1, 0, 0, 0);
info.setProductVersion(1, 0, 0, 0);
for (const l of info.getAllLanguagesForStringValues())
  info.setStringValues(l, {
    ProductName: "Last Bar", FileDescription: "Last Bar", CompanyName: "Shahal806",
    LegalCopyright: "Copyright (c) 2026 Shahal806. Made with LÖVE.",
    InternalName: "Last Bar", OriginalFilename: "Last Bar.exe",
  });
info.outputToResourceEntries(res.entries);
res.outputResource(exe);
fs.writeFileSync(to, Buffer.from(exe.generate()));
