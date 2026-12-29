# Sentaurus Visual N-2017.09, console Tcl. Aprire i tre PLX insieme
# in una nuova istanza. Evitare di rinominare le curve prima dello script.
proc ist_export_profiles {plot} {
    set all [list_curves -plot $plot]
    set views {
        {net {1e14 1e21} top_left {
            {netactive_channel {Channel (0 nm)} #18704B}
            {netactive_ldd {LDD (25 nm)} #C35B00}
            {netactive_sd {Drain (90 nm)} #164B99}}}
        {boron {1e17 1e21} bottom_left {
            {btotal_ldd {BTotal - LDD} #C35B00}
            {btotal_sd {BTotal - Drain} #164B99}}}
        {sd {2e19 2e20} bottom_left {
            {btotal_sd {BTotal - Drain} #164B99}
            {netactive_sd {|NetActive| - Drain} #AB2755}}}
    }
    foreach view $views {
        foreach item [lindex $view 3] {
            set aliases([lindex $item 1]) [lindex $item 0]
        }
    }
    foreach c $all {
        set label($c) [get_curve_prop $c -plot $plot -label]
        set name "$c $label($c)"
        if {[info exists aliases($label($c))]} {
            set key $aliases($label($c))
        } elseif {[regexp -nocase {(NetActive|BTotal)} $name -> var] &&
                  [regexp -nocase {NMOS_(channel|ldd|sd)} $name -> region]} {
            set key [string tolower "${var}_$region"]
        } else {
            continue
        }
        if {[info exists curve($key)]} {error "Curva duplicata: $key"}
        set curve($key) $c
    }
    foreach key {netactive_channel netactive_ldd netactive_sd btotal_ldd btotal_sd} {
        if {![info exists curve($key)]} {
            error "Manca $key. Verificare che i tre PLX siano aperti insieme in $plot."
        }
    }
    set dir [file join $::env(HOME) Desktop Doping_profiles_zoom]
    if {[llength [glob -nocomplain -directory $dir *.png]]} {set dir "${dir}_[clock seconds]"}
    file mkdir $dir
    set_axis_prop -plot $plot -axis x -type linear -title "Depth (um)"
    set_axis_prop -plot $plot -axis y -type log -title "Concentration (cm^-3)"
    catch {set_plot_prop -plot $plot -hide_title -show_legend}
    foreach view $views {
        foreach {tag limits location items} $view break
        set_curve_prop $all -plot $plot -hide -hide_legend
        foreach item $items {
            foreach {key short color} $item break
            set_curve_prop [list $curve($key)] -plot $plot -show -show_legend -label $short -color $color -line_width 3
        }
        set_axis_prop -plot $plot -axis y -range $limits
        set_legend_prop -plot $plot -location $location -label_font_size 16
        set path [file join $dir doping_$tag.png]
        set failed [catch {
            # La selezione delle curve puo' riattivare la scala automatica.
            # Impostare X per ultimo, a grafico completo.
            set_axis_prop -plot $plot -axis x -range {0 0.01}
            set xr [get_axis_prop -plot $plot -axis x -range]
            if {[llength $xr] != 2 || abs([lindex $xr 0]) > 1e-6 ||
                abs([lindex $xr 1] - 0.01) > 1e-6} {
                error "Zoom X non applicato per $tag. Limiti letti: $xr"
            }
            export_view $path -plots [list $plot] -resolution 2400x1300 -format PNG
        } result]
        foreach item $items {
            set c $curve([lindex $item 0])
            set_curve_prop [list $c] -plot $plot -label $label($c)
        }
        if {$failed} {
            set_curve_prop $all -plot $plot -show -show_legend
            error $result
        }
    }
    set_curve_prop $all -plot $plot -show -show_legend
    set_axis_prop -plot $plot -axis y -range {1e14 1e21}
    return "Esportazione completata in $dir"
}
ist_export_profiles Plot_1
