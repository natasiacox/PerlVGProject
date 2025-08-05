# Natasia Cox
# BCS 316
# May 6, 2025
# Capstone Final Project

use 5.30.3;

use strict;

use warnings;

use Text::CSV;

use Term::Menus;

use List::Util qw(min max);

use Text::Table::More qw(generate_table);

use Term::ANSIColor;


# Reading and parsing the 'ncvgsales' file consisting of the video game data

my $csv = Text::CSV->new ({binary => 1});

my $vgfile = 'ncvgsales.csv';

my @vgdata;

my $fh;

open($fh, "<", $vgfile) or die "Cannot open file: $vgfile! $!";

my $headrow = $csv->getline($fh);

# Loading the CSV rows into an array of hash references, where the keys are the header row

while (my $row = $csv->getline($fh)) {

	my %gamesinfo;
	
	for (my $i = 0; $i < @$headrow; $i++) {
	
		my $gameheader = $headrow->[$i];
		
		$gamesinfo{$gameheader} = $row->[$i];
	}

	push @vgdata, \%gamesinfo;
}

close $fh;

# Subroutine to show all the game titles in the file and returning the list

sub show_games {

	# Array of game data hashes

	my (@vgames) = @_;
	
	my @vgtitles;
	
	# For each loop to push each of the titles onto the vgtitles array
	
	foreach my $vidgame (@vgames) {
	
		push @vgtitles, $vidgame->{'TITLE'};
	
	}
	
	return @vgtitles;

}

# Subroutine for prompting input from the user

sub userprompt {

	my ($usermsg) = @_;
	
	print "$usermsg";
	
	chomp (my $userentry = <STDIN>);
	
	return $userentry;
}

# Subroutine for obtaining the top sales by for Platform, Year, Genre and Publisher

sub topsales_calculate {

my ($gamefields, @vgames) = @_;
 
my %topsales_fields;
 
 foreach my $vidgame (@vgames) {
 
 	# Retrieving the value of the specific field and  getting the game title and sales number
  	my $fieldkeys = $vidgame->{$gamefields};
 	my $vgametitle = $vidgame->{'TITLE'};
 	my $vgamesales = $vidgame->{'SALES'};
 	
 	# Removing non-numeric characters and clean the data
 	$vgamesales =~ s/[^0-9.]//g;
 	$vgamesales = 0 if $vgamesales eq "";
 	
 		# Storing the game with the highest sales for the specific field
 		if (!exists $topsales_fields{$fieldkeys} || $vgamesales > $topsales_fields{$fieldkeys}->{'SALES'} ) {
 	
 		$topsales_fields{$fieldkeys} = {
 		
 			TITLE => $vgametitle,
 			SALES => $vgamesales,
 		};
 	
 	}
 	
 }
	 return %topsales_fields;
 }
 
 # Subroutine for finding the top sales by platform given the year
 
 sub calculate_sales_platformyear {
 
 	my ($gamefields, $vg_year, @vgames) = @_;
 
 	my %topsales_platyear;
 	
 	foreach my $vidgame (@vgames) {
 	
 		next unless $vidgame->{'YEAR'} eq $vg_year;
 
  		my $keys = $vidgame->{$gamefields};
 	
 		my $vgametitle = $vidgame->{'TITLE'};
 		my $vgamesales = $vidgame->{'SALES'};
 		
 		if (!exists $topsales_platyear{$keys} || $vgamesales > $topsales_platyear{$keys}->{'SALES'} ) {
 	
 		# Update top platform sales for the year
 		$topsales_platyear{$keys} = {
 		
 			TITLE => $vgametitle,
 			SALES => $vgamesales,

 		};
 	
 	}
 	
 }	
 	return %topsales_platyear;
}

# Subroutine for finding the top sales by genre given the year

 sub calculate_sales_genreyear {
 
 	my ($gamefields, $vg_year, @vgames) = @_;
 
 	my %topsales_genreyear;
 	
 	foreach my $vidgame (@vgames) {
 	
 		next unless $vidgame->{'YEAR'} eq $vg_year;
 
  		my $keys = $vidgame->{$gamefields};
 		my $vgametitle = $vidgame->{'TITLE'};
 		my $vgamesales = $vidgame->{'SALES'};
 		
 		if (!exists $topsales_genreyear{$keys} || $vgamesales > $topsales_genreyear{$keys}->{'SALES'} ) {
 	
 		# Update top genre sales for the year
 		$topsales_genreyear{$keys} = {
 		
 			TITLE => $vgametitle,
 			SALES => $vgamesales,

 		};
 	
 	}
 	
 }
 	
 	return %topsales_genreyear;
}

# Subroutine for finding the top sales by publisher given the year

sub calculate_sales_publishyear {
 
 	my ($gamefields, $vg_year, @vgames) = @_;
 
 	my %topsales_publisheryear;
 	
 	foreach my $vidgame (@vgames) {
 	
 		next unless $vidgame->{'YEAR'} eq $vg_year;
 
  		my $keys = $vidgame->{$gamefields};
 		my $vgametitle = $vidgame->{'TITLE'};
 		my $vgamesales = $vidgame->{'SALES'};
 		
 		if (!exists $topsales_publisheryear{$keys} || $vgamesales > $topsales_publisheryear{$keys}->{'SALES'} ) {
 	
 		# Update top publisher sales for the year
 		$topsales_publisheryear{$keys} = {
 		
 			TITLE => $vgametitle,
 			SALES => $vgamesales,

 		};
 	
 	}
 	
 }
 	
 	return %topsales_publisheryear;
}

# Subroutine for finding the highest and lowest sales by Game 

sub highlow_salesgame {

    my (@vgames) = @_;
    
    # Hash to store the total sales for each game title
    my %totalsales_gametitle;
    
		foreach my $vidgame (@vgames) {
 	
 			my $vgametitle = $vidgame->{'TITLE'};
 			my $vgamesales = $vidgame->{'SALES'};
 
 	$vgamesales =~ s/[^0-9.]//g;
 	
 	if ($vgamesales eq "") {
 		$vgamesales = 0;
 	}
 	
 	else {
 		$vgamesales = $vgamesales + 0;
 	}
 	
 	# Add to the sales total of each game title
 	$totalsales_gametitle{$vgametitle} += $vgamesales;
 	
 	}
 	
 	# Finding the maximum/minimum sales values for each game title
 	my $maxvgsales = max (values %totalsales_gametitle);
 	my $minvgsales = min (values %totalsales_gametitle);
 	
 	# Arrays for titles with max and min sales
 	my @maxvgtitles;
 	my @minvgtitles;
 	
 	# Iterate through each game title in the hash
 	foreach my $vgametitle (keys %totalsales_gametitle) {
 	
 		# If the total sales for the current game match max sales, add the title to the array for highest-selling games
 		if ($totalsales_gametitle{$vgametitle} == $maxvgsales) {
 			push @maxvgtitles, $vgametitle;
 		}
 		# If the total sales for the current game match min sales, add the title to the array for lowest-selling games
 		if ($totalsales_gametitle{$vgametitle} == $minvgsales) {
 			push @minvgtitles, $vgametitle;
 		}
 	}
 	return ($maxvgsales, \@maxvgtitles, $minvgsales, \@minvgtitles);   
}

# Subroutine for finding the highest and lowest sales by Platform

sub highlow_salesplatform {

	my (@vgames) = @_;

	# Creating a hash to store total sales by platform
	my %totalPlatformSales;
	
	foreach my $vidgame (@vgames) {
 	
 			my $vgameplatform = $vidgame->{'PLATFORM'};
 			my $vgamesales = $vidgame->{'SALES'};
 
 		$vgamesales =~ s/[^0-9.]//g;
 		$vgamesales = 0 if $vgamesales eq "";
 	
 	 	$totalPlatformSales{$vgameplatform} += $vgamesales;
 	}
 	
 	my ($maxPlatformSales, $minPlatformSales);

	# Find maximum and minimum sales by platform
 	foreach my $gameplatform (keys %totalPlatformSales) {
 	
 		my $platsales = $totalPlatformSales{$gameplatform};
 		
 		$maxPlatformSales = $platsales if !defined $maxPlatformSales || $platsales > $maxPlatformSales;
 		$minPlatformSales = $platsales if !defined $minPlatformSales || $platsales < $minPlatformSales;
 	}
 	
 		# Arrays for platforms with max/min sales
 	 	my (@maxvg_platform, @minvg_platform);
 	
 	foreach my $vidgameplatform (keys %totalPlatformSales) {
 	
 			my $vgplatsales = $totalPlatformSales{$vidgameplatform};
 		
 			# If the total sales for the current platform match max/min sales, add the platform to their respective arrays
 			push @maxvg_platform, $vidgameplatform if $vgplatsales == $maxPlatformSales;
 			push @minvg_platform, $vidgameplatform if $vgplatsales == $minPlatformSales;
 		}
 	
 	return ($maxPlatformSales, \@maxvg_platform, $minPlatformSales,  \@minvg_platform);	
}

# Subroutine for finding the highest and lowest sales by Publisher

sub highlow_salespublisher {

my (@vgames) = @_;

	my %totalPublisherSales;
	
	foreach my $vidgame (@vgames) {
 	
 			my $vgamepublisher = $vidgame->{'PUBLISHER'};
 			my $vgamesales = $vidgame->{'SALES'};
 
 		$vgamesales =~ s/[^0-9.]//g;
 		$vgamesales = 0 if $vgamesales eq "";
 	 	$totalPublisherSales{$vgamepublisher} += $vgamesales;
 	}
 	
 	my ($publisher_maxsales, $publisher_minsales);
 	
 	# Find maximum and minimum sales by publisher
 	foreach my $pubsales (values %totalPublisherSales) {
 		$publisher_maxsales = $pubsales if !defined $publisher_maxsales || $pubsales > $publisher_maxsales;
 		$publisher_minsales = $pubsales if !defined $publisher_minsales || $pubsales < $publisher_minsales;
 	}
 	
 	# Arrays for publishers with max/min sales
 	my (@max_vgpublisher, @min_vgpublisher);
 	
 		foreach my $vidgamepub (keys %totalPublisherSales) {
 	
 			my $vgpubsales = $totalPublisherSales{$vidgamepub};
 		
 			# If the total sales for the current publisher match max/min sales, add the publisher to their respective arrays
 			push @max_vgpublisher, $vidgamepub if $vgpubsales == $publisher_maxsales;
 			push @min_vgpublisher, $vidgamepub if $vgpubsales == $publisher_minsales;
 		}
 	
 	return ($publisher_maxsales, \@max_vgpublisher, $publisher_minsales, \@min_vgpublisher);
 
}

# Subroutine for finding the highest and lowest sales by Year

sub highlow_salesyear {

 my (@vgames) = @_;
    
    my %totalsales_gameyear;
    
		foreach my $vidgame (@vgames) {
 	
 			my $vgameyear = $vidgame->{'YEAR'};
 			my $vgamesales = $vidgame->{'SALES'};
 
 	$vgamesales =~ s/[^0-9.]//g;
 	
 	if ($vgamesales eq "") {
 		$vgamesales = 0;
 	}
 	
 	else {
 		$vgamesales = $vgamesales + 0;
 	}
 	
 	$totalsales_gameyear{$vgameyear} += $vgamesales;
 	
 	}
 	
 	# Find maximum and minimum sales by year
 	my $maxvgsales = max (values %totalsales_gameyear);
 	my $minvgsales = min (values %totalsales_gameyear);
 	
 	my @maxvgyear;
 	my @minvgyear;
 	
 	foreach my $vgameyear (keys %totalsales_gameyear) {
 	
 		# If the total sales for the current year match max/min sales, add the year to their respective arrays
 		if ($totalsales_gameyear{$vgameyear} == $maxvgsales) {
 			push @maxvgyear, $vgameyear;
 		}
 		if ($totalsales_gameyear{$vgameyear} == $minvgsales) {
 			push @minvgyear, $vgameyear;
 		}
 	}
 	return ($maxvgsales, \@maxvgyear, $minvgsales, \@minvgyear);   
}
 
# Menu choices for viewing video game data

my @vgoptions = ('Show All Video Games', 'Top Sales by Platform', 'Top Sales by Year', 'Top Sales by Genre',
'Top Sales by Publisher', 'Top Sales by Platform (YEAR)', 'Top Sales by Genre (YEAR)',  
'Top Sales by Publisher (YEAR)', 'Highest/Lowest Sales by Game', 'Highest/Lowest Sales by Platform', 
'Highest/Lowest Sales by Publisher', 'Highest/Lowest Sales by Year');

my $banner = "Please Select an Option:";

# The menu is shown for the user to choose an option

my $selection = &pick(\@vgoptions, $banner); 

print "SELECTION = $selection\n\n";

# If the user selects this option, all of the video games in the list will be printed

if ($selection eq "Show All Video Games") {

	my @gamenames = show_games(@vgdata);
	
	foreach my $gametitle (@gamenames) {
	
		print "Title: $gametitle\n\n";
	}
	
}

# If the user selects this option, the top sales by each platform will be printed

if ($selection eq "Top Sales by Platform") {

	my %topsales_platform = topsales_calculate('PLATFORM', @vgdata);
	
	print colored("Sales by Platform\n", 'bold blue');
	
	# Comparing and printing the top sales by platform

	foreach my $vgameplatform (sort { $topsales_platform{$b}->{'SALES'} <=> $topsales_platform{$a}->{'SALES'}} keys %topsales_platform) {
	
		print colored("- $vgameplatform -\n", ' bold red');
 		print colored("Name: ", 'bold magenta') . colored("$topsales_platform{$vgameplatform}->{'TITLE'}\n", 'magenta');
 		my $vgsales = $topsales_platform{$vgameplatform}{'SALES'};
 		printf colored("Sales: ", 'bold cyan') . colored(sprintf("\$%.2f million\n\n", $vgsales), 'cyan'); 
 		
	}

}

# If the user selects this option, the top sales by each year will be printed

if ($selection eq "Top Sales by Year") {

print colored("Sales by Year\n", 'bold yellow');

my %topsales_year = topsales_calculate('YEAR', @vgdata);

	# Comparing and printing the top sales by year

	foreach my $vgameyear (sort { $topsales_year{$b}->{'SALES'} <=> $topsales_year{$a}->{'SALES'}} keys %topsales_year) {
	
		print colored("- $vgameyear -\n", 'bold green');
 		print colored("Name: ", 'bold blue') . colored("$topsales_year{$vgameyear}->{'TITLE'}\n", 'blue');
 		my $vgsales = $topsales_year{$vgameyear}->{'SALES'};
 		printf colored("Sales: ", 'bold cyan') . colored(sprintf("\$%.2f million\n\n", $vgsales), 'cyan'); 
	}

}

# If the user selects this option, the top sales by each genre will be printed

if ($selection eq "Top Sales by Genre") {

print colored("Sales by Genre\n", 'bold blue');

	my %topsales_genre = topsales_calculate('GENRE', @vgdata);
	
	# Comparing and printing the top sales by genre

	foreach my $vgamegenre (sort { $topsales_genre{$b}->{'SALES'} <=> $topsales_genre{$a}->{'SALES'}} keys %topsales_genre ) {
	
		print colored("- $vgamegenre -\n", 'bold red');
 		print colored("Name: ", 'bold magenta') . colored("$topsales_genre{$vgamegenre}->{'TITLE'}\n", 'magenta');
 		my $vgsales = $topsales_genre{$vgamegenre}{'SALES'};
 		printf colored("Sales: ", 'bold cyan') . colored(sprintf("\$%.2f million\n\n", $vgsales), 'cyan'); 
 		
	}

}

# If the user selects this option, the top sales by each publisher will be printed

if ($selection eq "Top Sales by Publisher") {

my %topsales_publisher = topsales_calculate('PUBLISHER', @vgdata);

print colored("Sales by Publisher\n", 'bold yellow');

	# Comparing and printing the top sales by publisher 

	foreach my $vgamepublisher (sort { $topsales_publisher{$b}->{'SALES'} <=> $topsales_publisher{$a}->{'SALES'}} keys %topsales_publisher) {
	
		print colored("- $vgamepublisher -\n", 'bold green');
 		print colored("Name: ", 'bold blue') . colored("$topsales_publisher{$vgamepublisher}->{'TITLE'}\n", 'blue');
 		my $vgsales = $topsales_publisher{$vgamepublisher}{'SALES'};
 		printf colored("Sales: ", 'bold cyan') . colored(sprintf("\$%.2f million\n\n", $vgsales), 'cyan');
 		
	}

}

# If the user selects this option, the top sales by each platform given the year will be printed

if ($selection eq "Top Sales by Platform (YEAR)") {

	my $input_year = userprompt("Enter a year: ");
	
	chomp ($input_year);
	
	print "\n\n";
	
	if ($input_year =~ /\d{4}/) {
	
		my %topsales_platformyear = calculate_sales_platformyear('PLATFORM', $input_year, @vgdata);
	
		print colored("Sales by Platform\n", 'bold blue');
		
	# Comparing and printing the top sales by platform given the year

	foreach my $vgameplatform (sort { $topsales_platformyear{$b}->{'SALES'} <=> $topsales_platformyear{$a}->{'SALES'}} keys %topsales_platformyear) {
	
		print colored("- $vgameplatform -\n", ' bold red');
 		print colored("Name: ", 'bold magenta') . colored("$topsales_platformyear{$vgameplatform}->{'TITLE'}\n", 'magenta');
 		my $vgsales = $topsales_platformyear{$vgameplatform}{'SALES'};
 		printf colored("Sales: ", 'bold cyan') . colored(sprintf("\$%.2f million\n\n", $vgsales), 'cyan'); 
	}
	
}	

# If the year the user inputs is invalid, they are prompted to enter a valid year

else {

	print "Invalid year format. Enter a year with 4 digits.\n";

}
	
}

# This choice will print the top sales by genre given the year

if ($selection eq "Top Sales by Genre (YEAR)") {

	my $input_year = userprompt("Enter a year: ");
	
	chomp ($input_year);
	
	print "\n\n";
	
	if ($input_year =~ /\d{4}/) {
	
		my %topsales_genreyear = calculate_sales_genreyear('GENRE', $input_year, @vgdata);
	
		print colored("Sales by Genre\n", 'bold blue');
		
	# Comparing and printing the top sales by publisher given the year

	foreach my $vgamegenre (sort { $topsales_genreyear{$b}->{'SALES'} <=> $topsales_genreyear{$a}->{'SALES'}} keys %topsales_genreyear) {
	
		print colored("- $vgamegenre -\n", 'bold red');
 		print colored("Name: ", 'bold magenta') . colored("$topsales_genreyear{$vgamegenre}->{'TITLE'}\n", 'magenta');
 		my $vgsales = $topsales_genreyear{$vgamegenre}{'SALES'};
 		printf colored("Sales: ", 'bold cyan') . colored(sprintf("\$%.2f million\n\n", $vgsales), 'cyan'); 
 		
	}
	
}	

# If the year the user inputs is invalid, they are prompted to enter a valid year

else {

	print "Invalid year format. Enter a year with 4 digits.\n";

	}
	
}

# This choice will print the top sales by publisher given the year

if ($selection eq "Top Sales by Publisher (YEAR)") {

	my $input_year = userprompt("Enter a year: ");
	
	chomp ($input_year);
	
	print "\n\n";
	
	if ($input_year =~ /\d{4}/) {
	
		my %topsales_publisheryear = calculate_sales_publishyear('PUBLISHER', $input_year, @vgdata);
		
		print colored("Sales by Publisher\n", 'bold yellow');
		
	# Comparing and printing the top sales by publisher given the year

	foreach my $vgamepublisher (sort { $topsales_publisheryear{$b}->{'SALES'} <=> $topsales_publisheryear{$a}->{'SALES'}} keys %topsales_publisheryear) {
	
		print colored("- $vgamepublisher -\n", 'bold green');
 		print colored("Name: ", 'bold blue') . colored("$topsales_publisheryear{$vgamepublisher}->{'TITLE'}\n", 'blue');
 		my $vgsales = $topsales_publisheryear{$vgamepublisher}{'SALES'};
 		printf colored("Sales: ", 'bold cyan') . colored(sprintf("\$%.2f million\n\n", $vgsales), 'cyan');
 		
	}
	
}	

# If the year the user inputs is invalid, they are prompted to enter a valid year

else {

	print "Invalid year format. Enter a year with 4 digits.\n";

}
	
}

# Selection choice for displaying the highest and lowest sales by game

if ($selection eq "Highest/Lowest Sales by Game") {

	my ($maxvgsales, $maxref_vgtitle, $minvgsales, $minref_vgtitle) = highlow_salesgame(@vgdata);
	
	# Printing the highest sales by game in a table
	
	print "Highest Sales by Game:\n";
	
	my @highsales_gametable = (["Title", "Sales"]);
	
	foreach my $vidgametitle (@$maxref_vgtitle) {
 	
 		 push @highsales_gametable, [$vidgametitle, sprintf("\$%.2f million", $maxvgsales)];
 		
 		}
 		
 	binmode STDOUT, "utf8";
 	print generate_table (
 			rows=>\@highsales_gametable, 
 			header_row => 1, 
 			separate_rows => 1,
 			border_style =>"ASCII::SingleLine",
 		);
 		
 	print "\n";
 	
 	# Printing the lowest sales by game in a table

 	print "Lowest Sales by Game:\n";
 	
 	my @lowsales_gametable = (["Title", "Sales"]);
 	
 	foreach my $vidgametitle (@$minref_vgtitle) {
 	
 		 push @lowsales_gametable, [$vidgametitle, sprintf("\$%.2f million", $minvgsales)];
 			
 		}
 	
 		binmode STDOUT, "utf8";
 		print generate_table (
 			rows => \@lowsales_gametable, 
 			header_row => 1, 
 			separate_rows => 1,
 			border_style =>"ASCII::SingleLine",
 		);

}

# Selection choice for displaying the highest and lowest sales by platform

if ($selection eq "Highest/Lowest Sales by Platform") {

my ($maxPlatformSales, $maxvg_platform, $minPlatformSales, $minvg_platform) = highlow_salesplatform(@vgdata);
	
	# Printing the highest sales by platform in a table
	
	print "Highest Sales by Platform:\n";
	
	my @platform_highSales = (["Platform", "Sales"]); 
	
	foreach my $gameplatform (@$maxvg_platform) {
	
		push @platform_highSales, [$gameplatform, sprintf("\$%.2f million", $maxPlatformSales)];
	}
 	

 	binmode STDOUT, "utf8";
 	print generate_table (
 			rows=>\@platform_highSales, 
 			header_row => 1, 
 			separate_rows => 1,
 			border_style =>"ASCII::SingleLine",
 		);
 		
 	print "\n";
 	
 	# Printing the lowest sales by platform in a table
 	
 	print "Lowest Sales by Platform:\n";
 	
 	my @platform_lowSales = (["Platform", "Sales"]);
 	
 	foreach my $gameplatform (@$minvg_platform) {
	
		push @platform_lowSales, [$gameplatform, sprintf("\$%.2f million", $minPlatformSales)];
	}
 	
 		binmode STDOUT, "utf8";
 		print generate_table (
 			rows => \@platform_lowSales, 
 			header_row => 1, 
 			separate_rows => 1,
 			border_style =>"ASCII::SingleLine",
 		);
 		
 	}
 		
# Selection choice to display the highest and lowest sales by publisher
 		
if ($selection eq "Highest/Lowest Sales by Publisher") {

my ($publisher_maxsales, $max_vgpublisher, $publisher_minsales, $min_vgpublisher) = highlow_salespublisher(@vgdata);

	# Printing the highest sales by publisher in a table
	
	print "Highest Sales by Publisher:\n";
	
	my @publisher_highSales = (["Publisher", "Sales"]);
	
	foreach my $gamepub (@$max_vgpublisher) {
	
		push @publisher_highSales, [$gamepub, sprintf("\$%.2f million", $publisher_maxsales)];
	}
	

 	binmode STDOUT, "utf8";
 	print generate_table (
 			rows=>\@publisher_highSales, 
 			header_row => 1, 
 			separate_rows => 1,
 			border_style =>"ASCII::SingleLine",
 		);
 		
 	print "\n";
 	
 	# Printing the lowest sales by publisher in a table
 	
 	print "Lowest Sales by Publisher:\n";
 	
 	my @publisher_lowSales = (["Publisher", "Sales"]);
 	 
 	foreach my $gamepub (@$min_vgpublisher) {
	
		push @publisher_lowSales, [$gamepub, sprintf("\$%.2f million", $publisher_minsales)];
	}
 	
 		binmode STDOUT, "utf8";
 		print generate_table (
 			rows => \@publisher_lowSales, 
 			header_row => 1, 
 			separate_rows => 1,
 			border_style =>"ASCII::SingleLine",
 		);

}	

# Selection choice to display the highest and lowest sales by year

if ($selection eq "Highest/Lowest Sales by Year") {

my ($maxvgsales, $maxref_vgyear, $minvgsales, $minref_vgyear) = highlow_salesyear(@vgdata);

	# Printing the highest sales by year in a table
	
	print "Highest Sales by Year:\n";
	
	my @highsales_gametable = (["Year", "Sales"]);
	
	foreach my $vidgameyear (@$maxref_vgyear) {
 	
 		 push @highsales_gametable, [$vidgameyear, sprintf("\$%.2f million", $maxvgsales)];
 		
 		}
 		
 	binmode STDOUT, "utf8";
 	print generate_table (
 			rows=>\@highsales_gametable, 
 			header_row => 1, 
 			separate_rows => 1,
 			border_style =>"ASCII::SingleLine",
 		);
 		
 	print "\n";

	# Printing the lowest sales by year in a table

 	print "Lowest Sales by Year:\n";
 	
 	my @lowsales_gametable = (["Year", "Sales"]);
 	
 	foreach my $vidgameyear (@$minref_vgyear) {
 	
 		 push @lowsales_gametable, [$vidgameyear, sprintf("\$%.2f million", $minvgsales)];
 			
 		}
 	
 		binmode STDOUT, "utf8";
 		print generate_table (
 			rows => \@lowsales_gametable, 
 			header_row => 1, 
 			separate_rows => 1,
 			border_style =>"ASCII::SingleLine",
 		);
} 		