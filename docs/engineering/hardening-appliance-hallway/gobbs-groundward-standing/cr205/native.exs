# The ordinary fixture shares the existing private Harbor and isolated succession controls.
"psm_thirtieth_restep_gobbs_cr201_cr205_" <> _ = System.fetch_env!("PSM_DEV_DATABASE")
Code.require_file("../cr201/native.exs", __DIR__)
