for f in *.mp3; do
    mv -- "$f" "$(echo "$f" | sed 's/ \[[^]]*\]\.mp3$/.mp3/')"
done
