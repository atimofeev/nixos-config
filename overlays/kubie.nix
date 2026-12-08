_final: prev:
{
  kubie = prev.kubie.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./patches/kubie-fish-4.9-prompt-escape.patch ];
  });
}
