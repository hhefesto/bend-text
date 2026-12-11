{
  description = "bend-text: Data.Text's functions on Bend's String (text, Data.Char)";

  inputs = {
    # the pinned Bend (2.0.39, with BendTT for --verdict), as mugen-app's
    bend-frp.url = "github:hhefesto/bend-frp";
    nixpkgs.follows = "bend-frp/nixpkgs";
  };

  outputs = inputs@{ self, nixpkgs, bend-frp, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      lib = pkgs.lib;
      bend = bend-frp.packages.${system}.bend;
      # the libraries this one imports (../bend-NAME/), put beside it
      deps = [  ];
      modules = [ "Case" "Uni" "Text" "Utf8" ];
      # what the hub's package holds beside hub/Package.bend and the LICENSE
      hubFiles = modules ++ [ "PROOF" "PROPOSED" ];
      # modules over foreign (C) effects: the check names those defs, and
      # nothing else may fail
      foreign = [ ];
      # run `script` in a writable copy of the source, its libraries beside it
      inSource = name: tools: script:
        pkgs.runCommand "bend-text-${name}" { nativeBuildInputs = [ bend ] ++ tools; } ''
          export HOME=$TMPDIR BEND_NO_TELEMETRY=1
          mkdir w
          cp -r ${self} w/bend-text
          ${lib.concatMapStrings (x: "cp -r ${inputs."bend-${x}"} w/bend-${x}\n") deps}
          chmod -R u+w w
          cd w/bend-text
          ${script}
          touch $out
        '';
    in {
      # the source, to put beside a Bend program as bend-text/
      packages.${system} = {
      default = pkgs.runCommand "bend-text" { } ''
        cp -r ${self} $out
        chmod u+w $out
        rm -f $out/flake.nix $out/flake.lock
      '';
      # the package for the Bend hub, as `bend Package.bend --publish
      # hhefesto-text@VERSION` takes it: hub/Package.bend (it imports every
      # module) beside the modules, their laws and proofs, and the LICENSE
      hub = pkgs.runCommand "bend-text-hub" { } ''
        mkdir $out
        cp ${self}/hub/Package.bend ${self}/LICENSE $out/
        cp ${lib.concatMapStringsSep " " (f: "${self}/${f}.bend") hubFiles} $out/
      '';
      };

      checks.${system} = {
        # the hub's package checks as it will be published, alone (an empty
        # BEND_LIB): its entry and all it imports, under --verdict; and it
        # holds those files and no others
        hub = pkgs.runCommand "bend-text-hub-check" { nativeBuildInputs = [ bend ]; } ''
          export HOME=$TMPDIR BEND_NO_TELEMETRY=1 BEND_LIB=$TMPDIR/lib
          mkdir $BEND_LIB
          cp -r ${self.packages.${system}.hub} w
          chmod -R u+w w
          cd w
          bend Package.bend --verdict 2>&1 | tee ../log
          grep -qx 'ALL PROOFS CHECK' ../log
          find . -type f | sort | tee ../files
          test "$(wc -l < ../files)" = ${toString (2 + builtins.length hubFiles)}
          cp ../log $out
        '';
        # its laws, proved, rechecked by the BendTT kernel
        proofs = inSource "proofs" [ ] ''
          bend PROOF.bend --verdict 2>&1 | tee proof.log
          grep -qx 'ALL PROOFS CHECK' proof.log
        '';
        # each mistake in probe/mutants/ caught by the laws
        mutants = inSource "mutants" [ pkgs.bash pkgs.patch ] ''
          bash ./mutants.sh
        '';
        # toLower and toUpper against the JavaScript engine's case mapping (the
        # same Unicode data as Data.Text's), on every code point
        case = inSource "case" [ pkgs.nodejs ] ''
          bend Text.bend -o text.mjs
          node probe/case.mjs ./text.mjs
        '';
        # Uni.bend's classes against GHC's (probe/uni.txt, probe/UniDump.hs's
        # dump), at both ends of each of its 1903 ranges
        uni = inSource "uni" [ pkgs.clang ] ''
          bend probe/Uni.bend -o uni
          ./uni probe/uni.txt | tee uni.log
          grep -qx '1903 same, 0 differ' uni.log
        '';
        modules = inSource "modules" [ ] (lib.concatMapStrings (m: ''
          echo "== ${m}"
          bend ${m}.bend --check-only 2>&1 | tee m.log
          grep -q 'ALL PROOFS CHECK' m.log
        '') modules + lib.concatMapStrings (m: ''
          echo "== ${m} (foreign effects)"
          bend ${m}.bend --check-only 2>&1 | tee m.log || true
          grep -q '^defs that depend on foreign effects: ' m.log
          ! grep -v -e '^SOME PROOFS FAIL$' -e '^Error: [0-9]* defs\? rel[a-z]* on unsafe or foreign code:$' \
            -e '^defs that depend on foreign effects: ' m.log
        '') foreign);
      };
    };
}
